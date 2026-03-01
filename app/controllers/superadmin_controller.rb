class SuperadminController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_superadmin!

  # GET /superadmin/dashboard-stats
  def dashboard_stats
    total_rev = Order.aggregate("SUM(total_price)")
    revenue_by_tenant = Tenant.includes(:orders).map { |t|
      { tenantId: t.id, tenantName: t.name, subdomain: t.subdomain,
        totalOrders: t.orders.count, totalRevenue: t.orders.sum(:total_price).to_f }
    }

    render json: {
      success: true,
      data: {
        totalTenants: Tenant.count,
        activeTenants: Tenant.where(is_active: true).count,
        totalUsers: User.count,
        totalProducts: Product.count,
        totalOrders: Order.count,
        totalRevenue: Order.sum(:total_price).to_f,
        tenantStats: revenue_by_tenant
      },
      message: 'Dashboard stats retrieved successfully'
    }
  end

  # GET /superadmin/system-stats
  def system_stats
    now = Time.current
    last30 = 30.days.ago
    last7 = 7.days.ago

    render json: {
      success: true,
      data: {
        totalTenants: Tenant.count,
        activeTenants: Tenant.where(is_active: true).count,
        inactiveTenants: Tenant.where(is_active: false).count,
        ordersLast30Days: Order.where("created_at >= ?", last30).count,
        ordersLast7Days: Order.where("created_at >= ?", last7).count,
        revenueLast30Days: Order.where("created_at >= ?", last30).sum(:total_price).to_f,
        newTenantsLast30Days: Tenant.where("created_at >= ?", last30).count
      },
      message: 'System stats retrieved successfully'
    }
  end

  # GET /superadmin/tenants
  def tenants
    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 10).to_i
    skip = (page - 1) * limit

    tenants = Tenant.all
    if params[:search].present?
      q = "%#{params[:search]}%"
      tenants = tenants.where("name ILIKE ? OR subdomain ILIKE ? OR email ILIKE ?", q, q, q)
    end

    sort_by = params[:sortBy] || 'created_at'
    sort_order = params[:sortOrder] || 'desc'
    total = tenants.count
    data = tenants.order(sort_by => sort_order).offset(skip).limit(limit)

    tenants_with_stats = data.map do |t|
      revenue = Order.where(tenant_id: t.id).sum(:total_price).to_f
      recent = Order.where(tenant_id: t.id).where("created_at >= ?", 30.days.ago).count
      t.as_json.merge(
        _count: { users: t.users.count, products: t.products.count, orders: t.orders.count, categories: t.categories.count },
        stats: { totalRevenue: revenue, recentOrders30Days: recent }
      )
    end

    render json: {
      success: true,
      data: { data: tenants_with_stats, pagination: { page: page, limit: limit, total: total, pages: (total.to_f / limit).ceil } },
      message: 'Tenants retrieved successfully'
    }
  end

  # GET /superadmin/tenants/:id
  def tenant_details
    tenant = Tenant.includes(:users).find_by(id: params[:id])
    unless tenant
      render json: { message: 'Tenant not found' }, status: :not_found
      return
    end

    revenue = Order.where(tenant_id: tenant.id).select("SUM(total_price) as total, AVG(total_price) as avg, COUNT(*) as cnt").first
    orders_by_status = Order.where(tenant_id: tenant.id).group(:status).count

    render json: {
      success: true,
      data: tenant.as_json(include: { users: { except: :password_digest } }).merge(
        _count: { users: tenant.users.count, products: tenant.products.count, orders: tenant.orders.count, categories: tenant.categories.count, customers: tenant.customers.count },
        stats: {
          totalRevenue: revenue&.total.to_f, averageOrderValue: revenue&.avg.to_f, totalOrders: revenue&.cnt.to_i,
          ordersByStatus: orders_by_status.map { |s, c| { status: s, count: c } }
        }
      ),
      message: 'Tenant details retrieved successfully'
    }
  end

  # PUT /superadmin/tenants/:id/status
  def update_tenant_status
    tenant = Tenant.find_by(id: params[:id])
    unless tenant
      render json: { message: 'Tenant not found' }, status: :not_found
      return
    end
    tenant.update!(is_active: params[:isActive])
    render json: { success: true, data: tenant, message: "Tenant #{params[:isActive] ? 'activated' : 'deactivated'} successfully" }
  end

  # DELETE /superadmin/tenants/:id
  def delete_tenant
    tenant = Tenant.find_by(id: params[:id])
    unless tenant
      render json: { message: 'Tenant not found' }, status: :not_found
      return
    end
    tenant.destroy
    render json: { success: true, data: nil, message: 'Tenant deleted successfully' }
  end

  # POST /superadmin/impersonate/:tenant_id
  def impersonate
    tenant = Tenant.find_by(id: params[:tenant_id])
    unless tenant
      render json: { message: 'Tenant not found' }, status: :not_found
      return
    end
    render json: {
      success: true,
      data: { tenant: tenant, redirectUrl: "/#{tenant.subdomain}/admin" },
      message: 'Impersonation data retrieved'
    }
  end
end
