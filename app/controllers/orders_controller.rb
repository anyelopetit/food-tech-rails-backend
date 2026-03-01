class OrdersController < ApplicationController
  before_action :authenticate_user!

  # POST /orders
  def create
    ActiveRecord::Base.transaction do
      # Find or create customer
      customer = nil
      if params[:customerPhone].present?
        customer = Customer.find_by(phone: params[:customerPhone], tenant_id: current_tenant_id)
        unless customer
          customer = Customer.create!(
            name: params[:customerName],
            phone: params[:customerPhone],
            email: params[:customerEmail],
            tenant_id: current_tenant_id
          )
        end
      end

      # Calculate order totals
      subtotal = 0
      items_data = []
      (params[:items] || []).each do |item|
        product = Product.find_by(id: item[:productId], tenant_id: current_tenant_id)
        raise ActiveRecord::RecordNotFound, "Product #{item[:productId]} not found" unless product

        item_price = product.price * item[:quantity].to_i
        additionals_price = 0

        if item[:additionalIds].present?
          additionals = Additional.where(id: item[:additionalIds], is_available: true)
          additionals_price = additionals.sum(:price) * item[:quantity].to_i
        end

        subtotal += item_price + additionals_price
        items_data << {
          product_id: product.id,
          quantity: item[:quantity].to_i,
          unit_price: product.price,
          total_price: item_price + additionals_price,
          notes: item[:notes],
          station: product.station,
          additional_ids: item[:additionalIds] || []
        }
      end

      # Apply discount
      discount_amount = 0
      discount = nil
      if params[:discountCode].present?
        discount = Discount.find_by(code: params[:discountCode], tenant_id: current_tenant_id, is_active: true)
        if discount
          if discount.min_order_amount && subtotal < discount.min_order_amount
            raise StandardError, "Minimum order amount for this discount is #{discount.min_order_amount}"
          end
          discount_amount = if discount.percentage?
            amt = (subtotal * discount.amount / 100)
            discount.max_discount_amount ? [amt, discount.max_discount_amount].min : amt
          else
            discount.amount
          end
        end
      end

      # Delivery fee
      delivery_fee = params[:orderType] == 'DELIVERY' ? 100 : 0
      tax_amount = subtotal * 0.10
      total_price = subtotal - discount_amount + delivery_fee + tax_amount

      # Generate order number
      today = Date.current.strftime('%Y%m%d')
      today_count = Order.where(tenant_id: current_tenant_id)
                         .where("created_at >= ?", Date.current.beginning_of_day)
                         .count + 1
      order_number = "#{today}#{today_count.to_s.rjust(3, '0')}"

      estimated_time = (items_data.size * 5) + 10

      order = Order.create!(
        order_number: order_number,
        status: :new_order,
        total_price: total_price,
        subtotal: subtotal,
        tax_amount: tax_amount,
        discount_amount: discount_amount,
        delivery_fee: delivery_fee,
        order_type: (params[:orderType] || 'DINE_IN').downcase,
        delivery_address: params[:deliveryAddress],
        table_id: params[:tableId],
        notes: params[:notes],
        estimated_time: estimated_time,
        tenant_id: current_tenant_id,
        customer_id: customer&.id,
        discount_id: discount&.id
      )

      # Create order items
      items_data.each do |item_data|
        additional_ids = item_data.delete(:additional_ids)
        oi = order.order_items.create!(item_data)

        additional_ids&.each do |aid|
          additional = Additional.find(aid)
          oi.order_item_additionals.create!(
            additional_id: aid,
            quantity: 1,
            unit_price: additional.price,
            total_price: additional.price
          )
        end
      end

      # Create status history
      order.order_status_histories.create!(status: :new_order, notes: 'Order created')

      # Update customer stats
      if customer
        customer.update!(
          total_orders: customer.total_orders + 1,
          total_spent: customer.total_spent + total_price,
          last_order_date: Time.current
        )
      end

      # Update discount usage
      discount&.increment!(:usage_count)

      render json: order.as_json(include: {
        order_items: { include: { product: { only: [:id, :name, :image] }, order_item_additionals: { include: :additional } } },
        customer: {}
      }), status: :created
    end
  rescue ActiveRecord::RecordNotFound, StandardError => e
    render json: { message: e.message }, status: :bad_request
  end

  # GET /orders
  def index
    orders = Order.where(tenant_id: current_tenant_id).includes(:customer, :order_items)

    orders = orders.where(status: params[:status].downcase) if params[:status].present?
    orders = orders.where(order_type: params[:orderType].downcase) if params[:orderType].present?
    orders = orders.order(created_at: :desc)

    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 20).to_i
    total = orders.count
    data = orders.offset((page - 1) * limit).limit(limit)

    render json: {
      data: data.as_json(include: {
        customer: { only: [:id, :name, :phone] },
        order_items: { include: { product: { only: [:id, :name, :image] } } }
      }),
      meta: { current_page: page, per_page: limit, last_page: (total.to_f / limit).ceil, total: total }
    }
  end

  # GET /orders/stats
  def stats
    tenant_orders = Order.where(tenant_id: current_tenant_id)

    today = Date.current.beginning_of_day
    today_orders = tenant_orders.where("created_at >= ?", today).where.not(status: :cancelled)

    render json: {
      totalOrders: tenant_orders.count,
      todayOrders: today_orders.count,
      todayRevenue: today_orders.sum(:total_price).to_f,
      pendingOrders: tenant_orders.where(status: [:new_order, :confirmed, :preparing]).count,
      completedOrders: tenant_orders.where(status: :delivered).count,
      cancelledOrders: tenant_orders.where(status: :cancelled).count,
      averageOrderValue: tenant_orders.where.not(status: :cancelled).average(:total_price)&.to_f || 0
    }
  end

  # GET /orders/:id
  def show
    order = Order.where(tenant_id: current_tenant_id)
                 .includes(order_items: [:product, order_item_additionals: :additional], customer: {}, payments: {})
                 .find_by(id: params[:id])

    if order
      render json: order.as_json(include: {
        order_items: { include: { product: {}, order_item_additionals: { include: :additional } } },
        customer: {},
        payments: {},
        order_status_histories: {}
      })
    else
      render json: { message: 'Order not found' }, status: :not_found
    end
  end

  # PATCH /orders/:id
  def update
    order = Order.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless order
      render json: { message: 'Order not found' }, status: :not_found
      return
    end

    if order.update(order_update_params)
      render json: order
    else
      render json: { message: order.errors.full_messages.join(', ') }, status: :bad_request
    end
  end

  # PATCH/PUT /orders/:id/status
  def update_status
    order = Order.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless order
      render json: { message: 'Order not found' }, status: :not_found
      return
    end

    new_status = params[:status]&.downcase
    order.update!(status: new_status)

    # Track preparation times
    case new_status
    when 'preparing'
      order.update!(preparation_started_at: Time.current)
    when 'ready'
      order.update!(preparation_completed_at: Time.current)
    end

    # Create status history
    order.order_status_histories.create!(status: new_status, notes: params[:notes])

    # Broadcast via ActionCable
    ActionCable.server.broadcast("tenant_#{current_tenant_id}", { event: 'order_update', data: order })
    if new_status == 'ready'
      ActionCable.server.broadcast("kitchen_#{current_tenant_id}", { event: 'order_ready', data: order })
    end

    render json: order.as_json(include: { order_items: { include: :product }, customer: {} })
  rescue ArgumentError => e
    render json: { message: "Invalid status: #{params[:status]}" }, status: :bad_request
  end

  # DELETE /orders/:id
  def destroy
    order = Order.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless order
      render json: { message: 'Order not found' }, status: :not_found
      return
    end

    order.destroy
    render json: { message: 'Order deleted successfully' }
  end

  private

  def order_update_params
    params.permit(:notes, :deliveryAddress, :tableId, :estimatedTime)
          .transform_keys { |k| k.underscore }
  end
end
