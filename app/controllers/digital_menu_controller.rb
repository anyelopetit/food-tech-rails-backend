class DigitalMenuController < ApplicationController
  skip_before_action :set_tenant_from_header

  before_action :resolve_menu_tenant

  # GET /menu/config
  def config
    config = DigitalMenuConfig.find_by(tenant_id: @menu_tenant_id)
    config ? (render json: config) : (render json: { message: 'Config not found' }, status: :not_found)
  end

  # GET /menu/categories
  def categories
    cats = Category.where(tenant_id: @menu_tenant_id, is_visible: true).order(:order)
    render json: cats
  end

  # GET /menu/products
  def products
    prods = Product.where(tenant_id: @menu_tenant_id, is_visible: true, is_available: true).includes(:category, :product_variations)
    prods = prods.where(category_id: params[:categoryId]) if params[:categoryId].present?
    prods = prods.where("name ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    if params[:tags].present?
      tags = params[:tags].is_a?(Array) ? params[:tags] : params[:tags].split(',')
      prods = prods.where("tags && ARRAY[?]::text[]", tags)
    end
    render json: prods.as_json(include: { category: { only: [:id, :name] }, product_variations: {} })
  end

  # GET /menu/promotions
  def promotions
    now = Time.current
    today_dow = now.strftime('%A').upcase
    discounts = Discount.where(tenant_id: @menu_tenant_id, is_active: true)
                        .where("start_date IS NULL OR start_date <= ?", now)
                        .where("end_date IS NULL OR end_date >= ?", now)

    active = discounts.select { |d|
      d.applicable_days.blank? || d.applicable_days.empty? || d.applicable_days.include?(today_dow)
    }.select { |d|
      d.usage_limit.nil? || d.usage_count < d.usage_limit
    }

    render json: active
  end

  # GET /menu/combos
  def combos
    render json: []
  end

  # POST /menu/orders
  def create_order
    ActiveRecord::Base.transaction do
      # Handle customer
      customer = nil
      if params[:customerPhone].present?
        customer = Customer.find_by(phone: params[:customerPhone], tenant_id: @menu_tenant_id)
        unless customer
          customer = Customer.create!(
            name: params[:customerName] || 'Cliente Digital Menu',
            phone: params[:customerPhone],
            email: params[:customerEmail],
            tenant_id: @menu_tenant_id
          )
        end
      end

      # Calculate items
      subtotal = 0
      items_data = []
      (params[:items] || []).each do |item|
        product = Product.find_by(id: item[:productId], tenant_id: @menu_tenant_id, is_available: true)
        raise ActiveRecord::RecordNotFound, "Product not found or unavailable" unless product
        qty = item[:quantity].to_i
        item_total = product.price * qty
        subtotal += item_total
        items_data << { product_id: product.id, quantity: qty, unit_price: product.price, total_price: item_total, notes: item[:notes], station: product.station }
      end

      # Discount
      discount_amount = 0
      discount = nil
      if params[:discountCode].present?
        discount = Discount.find_by(code: params[:discountCode], tenant_id: @menu_tenant_id, is_active: true)
        if discount
          discount_amount = discount.percentage? ? (subtotal * discount.amount / 100) : discount.amount
          discount_amount = [discount_amount, discount.max_discount_amount].min if discount.max_discount_amount
        end
      end

      delivery_fee = params[:orderType]&.upcase == 'DELIVERY' ? 100 : 0
      tax_amount = subtotal * 0.10
      total_price = subtotal - discount_amount + delivery_fee + tax_amount

      today = Date.current.strftime('%Y%m%d')
      count = Order.where(tenant_id: @menu_tenant_id).where("created_at >= ?", Date.current.beginning_of_day).count + 1
      order_number = "#{today}#{count.to_s.rjust(3, '0')}"

      order = Order.create!(
        order_number: order_number, status: :new_order,
        total_price: total_price, subtotal: subtotal, tax_amount: tax_amount,
        discount_amount: discount_amount, delivery_fee: delivery_fee,
        order_type: (params[:orderType] || 'TAKEAWAY').downcase,
        delivery_address: params[:deliveryAddress], notes: params[:notes],
        estimated_time: (items_data.size * 5) + 10,
        tenant_id: @menu_tenant_id, customer_id: customer&.id, discount_id: discount&.id
      )

      items_data.each { |d| order.order_items.create!(d) }
      order.order_status_histories.create!(status: :new_order, notes: 'Digital menu order')

      if customer
        customer.update!(total_orders: customer.total_orders + 1, total_spent: customer.total_spent + total_price, last_order_date: Time.current)
      end
      discount&.increment!(:usage_count)

      ActionCable.server.broadcast("tenant_#{@menu_tenant_id}", { event: 'new_order', data: order })

      render json: order.as_json(include: { order_items: { include: :product }, customer: {} }), status: :created
    end
  rescue ActiveRecord::RecordNotFound, StandardError => e
    render json: { message: e.message }, status: :bad_request
  end

  private

  def resolve_menu_tenant
    subdomain = request.headers['X-Tenant-Subdomain'] || request.headers['X-Tenant-Context']
    unless subdomain
      render json: { message: 'Tenant subdomain header is required' }, status: :bad_request
      return
    end
    tenant = Tenant.find_by(subdomain: subdomain)
    unless tenant&.is_active
      render json: { message: 'Restaurant not found or inactive' }, status: :not_found
      return
    end
    @menu_tenant_id = tenant.id
  end
end
