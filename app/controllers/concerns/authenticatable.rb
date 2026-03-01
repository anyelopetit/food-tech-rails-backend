module Authenticatable
  extend ActiveSupport::Concern

  included do
    before_action :set_tenant_from_header
  end

  private

  def authenticate_user!
    token = extract_token
    unless token
      render json: { message: 'Unauthorized: No token provided' }, status: :unauthorized
      return
    end

    payload = JwtHelper.decode(token)
    unless payload
      render json: { message: 'Unauthorized: Invalid token' }, status: :unauthorized
      return
    end

    @current_user = User.find_by(id: payload[:sub])
    unless @current_user
      render json: { message: 'Unauthorized: User not found' }, status: :unauthorized
      return
    end

    @current_tenant_id = @current_user.tenant_id
  end

  def current_user
    @current_user
  end

  def current_tenant_id
    @current_tenant_id || request.env['tenant_id']
  end

  def authorize_roles!(*roles)
    unless roles.map(&:to_s).include?(current_user&.role)
      render json: { message: 'Forbidden: Insufficient permissions' }, status: :forbidden
    end
  end

  def authorize_superadmin!
    unless current_user&.superadmin?
      render json: { message: 'Forbidden: Only SuperAdmins can access this resource' }, status: :forbidden
    end
  end

  def extract_token
    header = request.headers['Authorization']
    return nil unless header&.start_with?('Bearer ')
    header.split(' ').last
  end

  def set_tenant_from_header
    tenant_context = request.headers['X-Tenant-Context']
    if tenant_context.present? && tenant_context != 'superadmin'
      tenant = Tenant.find_by(subdomain: tenant_context)
      if tenant&.is_active
        request.env['tenant_id'] = tenant.id
        request.env['tenant'] = tenant
      end
    end
  end
end
