class CustomersController < ApplicationController
  before_action :authenticate_user!

  def create
    normalized = Customer.normalize_phone(params[:phone])
    if params[:document].present? && Customer.exists?(document: params[:document], tenant_id: current_tenant_id)
      render json: { message: 'Ya existe un cliente con este documento.' }, status: :bad_request
      return
    end
    if normalized.present?
      existing = Customer.where(tenant_id: current_tenant_id).select { |c| Customer.normalize_phone(c.phone) == normalized }
      if existing.any?
        render json: { message: 'Ya existe un cliente con este teléfono.' }, status: :bad_request
        return
      end
    end

    customer = Customer.create!(customer_params.merge(tenant_id: current_tenant_id))
    render json: customer, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def index
    customers = Customer.where(tenant_id: current_tenant_id)
    if params[:search].present?
      q = "%#{params[:search]}%"
      customers = customers.where("name ILIKE ? OR email ILIKE ? OR phone ILIKE ?", q, q, q)
    end
    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 20).to_i
    total = customers.count
    data = customers.includes(:orders).order(created_at: :desc).offset((page - 1) * limit).limit(limit)

    render json: {
      data: data.as_json(include: { orders: { only: [:id, :order_number, :status, :total_price, :created_at], limit: 5 } }),
      meta: { current_page: page, per_page: limit, last_page: (total.to_f / limit).ceil, total: total }
    }
  end

  def stats
    customers = Customer.where(tenant_id: current_tenant_id)
    first_of_month = Date.current.beginning_of_month
    orders = Order.where(tenant_id: current_tenant_id)

    render json: {
      totalCustomers: customers.count,
      newThisMonth: customers.where("created_at >= ?", first_of_month).count,
      withOrders: customers.where("total_orders > 0").count,
      averageOrderValue: (orders.average(:total_price)&.to_f || 0).round(2)
    }
  end

  def find_by_document
    customer = Customer.find_by(document: params[:document], tenant_id: current_tenant_id)
    customer ? (render json: customer) : (render json: { message: 'No se encontró un cliente con ese documento.' }, status: :not_found)
  end

  def find_by_phone
    normalized = Customer.normalize_phone(params[:phone])
    customer = Customer.where(tenant_id: current_tenant_id).find { |c| Customer.normalize_phone(c.phone) == normalized }
    customer ? (render json: customer) : (render json: { message: 'Customer not found' }, status: :not_found)
  end

  def show
    customer = Customer.where(tenant_id: current_tenant_id).includes(orders: { order_items: :product }).find_by(id: params[:id])
    customer ? (render json: customer.as_json(include: { orders: { include: { order_items: { include: { product: { include: :category } } } } } })) : (render json: { message: 'Customer not found' }, status: :not_found)
  end

  def update
    customer = Customer.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless customer
      render json: { message: 'Customer not found' }, status: :not_found
      return
    end
    customer.update!(customer_params)
    render json: customer
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def destroy
    customer = Customer.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless customer
      render json: { message: 'Customer not found' }, status: :not_found
      return
    end
    customer.destroy
    render json: { message: 'Customer deleted successfully' }
  end

  private

  def customer_params
    params.permit(:name, :email, :phone, :address, :notes, :document).transform_keys { |k| k.underscore }
  end
end
