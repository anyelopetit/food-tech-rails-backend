class AuthController < ApplicationController
  skip_before_action :set_tenant_from_header, only: [:superadmin_login]
  before_action :authenticate_user!, only: [:profile]

  # POST /auth/login
  def login
    user = User.find_by(email: params[:email], tenant_id: current_tenant_id)

    unless user&.authenticate(params[:password])
      render json: { message: 'Invalid credentials' }, status: :unauthorized
      return
    end

    user.update(last_login_at: Time.current)

    payload = { email: user.email, sub: user.id, role: user.role, tenantId: user.tenant_id }
    token = JwtHelper.encode(payload)

    render json: {
      access_token: token,
      user: {
        id: user.id,
        email: user.email,
        firstName: user.first_name,
        lastName: user.last_name,
        role: user.role
      }
    }
  end

  # POST /auth/register
  def register
    existing = User.find_by(email: params[:email], tenant_id: current_tenant_id)
    if existing
      render json: { message: 'User with this email already exists' }, status: :bad_request
      return
    end

    user = User.new(
      first_name: params[:firstName],
      last_name: params[:lastName],
      email: params[:email],
      password: params[:password],
      role: params[:role] || 'staff',
      tenant_id: current_tenant_id
    )

    if user.save
      render json: user.as_json(except: [:password_digest]), status: :created
    else
      render json: { message: user.errors.full_messages.join(', ') }, status: :bad_request
    end
  end

  # POST /auth/superadmin/login
  def superadmin_login
    user = User.find_by(email: params[:email], role: :superadmin)

    unless user&.authenticate(params[:password])
      render json: { message: 'Invalid credentials or not a superadmin' }, status: :unauthorized
      return
    end

    user.update(last_login_at: Time.current)

    payload = { email: user.email, sub: user.id, role: user.role, tenantId: user.tenant_id }
    token = JwtHelper.encode(payload)

    render json: {
      access_token: token,
      user: {
        id: user.id,
        email: user.email,
        firstName: user.first_name,
        lastName: user.last_name,
        role: user.role
      }
    }
  end

  # GET /auth/profile
  def profile
    render json: current_user.as_json(except: [:password_digest])
  end
end
