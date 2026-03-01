class TenantsController < ApplicationController
  before_action :authenticate_user!, except: [:find_by_subdomain]

  # POST /tenants
  def create
    tenant = Tenant.new(tenant_params)
    tenant.schema = "restaurant_#{tenant.subdomain}"

    if Tenant.exists?(subdomain: tenant.subdomain)
      render json: { message: 'Subdomain already exists' }, status: :conflict
      return
    end

    ActiveRecord::Base.transaction do
      tenant.save!

      # Create admin user
      admin_email = params[:email] || "admin@#{tenant.subdomain}.com"
      admin_password = params[:adminPassword] || 'admin123'
      User.create!(
        email: admin_email,
        password: admin_password,
        first_name: 'Admin',
        last_name: tenant.name,
        role: :admin,
        is_active: true,
        tenant: tenant
      )

      # Create digital menu config
      DigitalMenuConfig.create!(
        tenant: tenant,
        primary_color: '#FF6B35',
        secondary_color: '#F7931E',
        banner_url: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=1200',
        social_links: {},
        is_active: true
      )
    end

    render json: tenant, status: :created
  end

  # GET /tenants
  def index
    tenants = Tenant.all.order(created_at: :desc)
    render json: tenants
  end

  # GET /tenants/:subdomain
  def find_by_subdomain
    tenant = Tenant.find_by(subdomain: params[:subdomain])
    if tenant
      render json: { success: true, data: tenant }
    else
      render json: { success: false, message: 'Tenant not found' }, status: :not_found
    end
  end

  # GET /tenants/id/:id
  def find_by_id
    tenant = Tenant.find_by(id: params[:id])
    if tenant
      render json: tenant
    else
      render json: { message: 'Tenant not found' }, status: :not_found
    end
  end

  # PUT /tenants/:id
  def update
    tenant = Tenant.find_by(id: params[:id])
    unless tenant
      render json: { message: 'Tenant not found' }, status: :not_found
      return
    end

    if tenant.update(tenant_params)
      render json: tenant
    else
      render json: { message: tenant.errors.full_messages.join(', ') }, status: :bad_request
    end
  end

  # DELETE /tenants/:id
  def destroy
    tenant = Tenant.find_by(id: params[:id])
    unless tenant
      render json: { message: 'Tenant not found' }, status: :not_found
      return
    end

    tenant.destroy
    render json: { message: 'Tenant deleted successfully' }
  end

  # POST /tenants/refresh-cors
  def refresh_cors
    render json: { message: 'CORS configuration refreshed' }
  end

  private

  def tenant_params
    params.permit(:name, :subdomain, :address, :phone, :email, :logo, :description, :isActive)
      .transform_keys { |k| k.underscore }
  end
end
