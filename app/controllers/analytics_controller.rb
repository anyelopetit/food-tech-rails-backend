class AnalyticsController < ApplicationController
  before_action :authenticate_user!

  # GET /analytics/dashboard-stats
  def dashboard_stats
    tid = current_tenant_id
    today = Date.current.beginning_of_day
    orders = Order.where(tenant_id: tid)

    render json: {
      pendingOrders: orders.where(status: [:new_order, :confirmed, :preparing]).count,
      salesToday: orders.where("created_at >= ?", today).where.not(status: :cancelled).sum(:total_price).to_f,
      avgPreparationTime: avg_prep_time(tid),
      activeProducts: Product.where(tenant_id: tid, is_available: true).count
    }
  end

  # GET /analytics/sales-by-category
  def sales_by_category
    results = Category.where(tenant_id: current_tenant_id).includes(products: { order_items: :order }).map do |cat|
      items = cat.products.flat_map(&:order_items).select { |oi| !oi.order.cancelled? && within_range?(oi.created_at) }
      { category: cat.name, totalSales: items.sum(&:total_price).to_f, totalOrders: items.size }
    end
    render json: results.sort_by { |r| -r[:totalSales] }
  end

  # GET /analytics/orders-by-hour
  def orders_by_hour
    orders = Order.where(tenant_id: current_tenant_id).where.not(status: :cancelled)
    orders = orders.where("created_at >= ?", params[:startDate]) if params[:startDate].present?
    orders = orders.where("created_at <= ?", params[:endDate]) if params[:endDate].present?
    hourly = orders.group("EXTRACT(HOUR FROM created_at)::integer").count
    render json: (0..23).map { |h| { hour: h, count: hourly[h] || 0 } }
  end

  # GET /analytics/orders-by-weekday
  def orders_by_weekday
    orders = Order.where(tenant_id: current_tenant_id).where.not(status: :cancelled)
    orders = apply_date_range(orders)
    daily = orders.group("EXTRACT(DOW FROM created_at)::integer").count
    days = %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday]
    render json: days.each_with_index.map { |d, i| { day: d, count: daily[i] || 0 } }
  end

  # GET /analytics/order-types
  def order_types
    orders = Order.where(tenant_id: current_tenant_id).where.not(status: :cancelled)
    orders = apply_date_range(orders)
    render json: orders.group(:order_type).count.map { |k, v| { type: k, count: v } }
  end

  # GET /analytics/product-margins
  def product_margins
    products = Product.where(tenant_id: current_tenant_id).where("price > 0").order("(price - cost) / price DESC").limit(10)
    render json: products.map { |p|
      margin = p.price > 0 ? ((p.price - p.cost) / p.price * 100).round(2) : 0
      { id: p.id, name: p.name, price: p.price.to_f, cost: p.cost.to_f, margin: margin }
    }
  end

  # GET /analytics/kitchen-performance
  def kitchen_performance
    orders = Order.where(tenant_id: current_tenant_id).where.not(preparation_started_at: nil, preparation_completed_at: nil)
    orders = apply_date_range(orders)

    render json: orders.includes(:order_items).group_by { |o|
      o.order_items.first&.station || 'unknown'
    }.map { |station, ords|
      times = ords.map { |o| ((o.preparation_completed_at - o.preparation_started_at) / 60.0).round(1) }
      { station: station, avgPrepTime: (times.sum / times.size.to_f).round(1), totalOrders: ords.size }
    }
  end

  # GET /analytics/product-abc-analysis
  def product_abc_analysis
    items = OrderItem.joins(:order).where(orders: { tenant_id: current_tenant_id, status: :delivered })
    items = items.where("orders.created_at >= ?", params[:startDate]) if params[:startDate].present?
    items = items.where("orders.created_at <= ?", params[:endDate]) if params[:endDate].present?

    product_sales = items.group(:product_id).select("product_id, SUM(order_items.total_price) as revenue, COUNT(*) as qty")
    total_revenue = product_sales.sum { |ps| ps.revenue.to_f }

    sorted = product_sales.sort_by { |ps| -ps.revenue.to_f }
    cumulative = 0
    render json: sorted.map { |ps|
      product = Product.find_by(id: ps.product_id)
      cumulative += ps.revenue.to_f
      pct = total_revenue > 0 ? (cumulative / total_revenue * 100).round(2) : 0
      classification = pct <= 80 ? 'A' : pct <= 95 ? 'B' : 'C'
      { id: ps.product_id, name: product&.name, revenue: ps.revenue.to_f, quantity: ps.qty, classification: classification, cumulativePercentage: pct }
    }
  end

  # GET /analytics/profitability
  def profitability
    orders = Order.where(tenant_id: current_tenant_id, status: :delivered)
    orders = apply_date_range(orders)

    revenue = orders.sum(:total_price).to_f
    cogs = OrderItem.joins(:order, :product).where(orders: { tenant_id: current_tenant_id, status: :delivered }).sum("products.cost * order_items.quantity").to_f
    ops = OperationalCost.where(tenant_id: current_tenant_id)
    ops = ops.where("date >= ?", params[:startDate]) if params[:startDate].present?
    ops = ops.where("date <= ?", params[:endDate]) if params[:endDate].present?
    op_costs = ops.sum(:amount).to_f

    gross = revenue - cogs
    net = gross - op_costs

    render json: {
      revenue: revenue, cogs: cogs, grossProfit: gross, operationalCosts: op_costs,
      netProfit: net, grossMargin: revenue > 0 ? (gross / revenue * 100).round(2) : 0,
      netMargin: revenue > 0 ? (net / revenue * 100).round(2) : 0,
      roi: cogs > 0 ? (gross / cogs * 100).round(2) : 0
    }
  end

  # GET /analytics/operational-kpis
  def operational_kpis
    range = 30.days.ago..Time.current
    orders = Order.where(tenant_id: current_tenant_id, created_at: range).where.not(status: :cancelled)

    render json: {
      totalOrders: orders.count,
      avgOrderValue: (orders.average(:total_price)&.to_f || 0).round(2),
      avgPrepTime: avg_prep_time(current_tenant_id),
      cancelRate: Order.where(tenant_id: current_tenant_id, status: :cancelled, created_at: range).count.to_f / [orders.count, 1].max * 100
    }
  end

  # GET /analytics/sales-trends
  def sales_trends
    period = params[:period] || 'weekly'
    orders = Order.where(tenant_id: current_tenant_id).where.not(status: :cancelled)
    orders = apply_date_range(orders)

    group_expr = case period
                 when 'daily' then "DATE(created_at)"
                 when 'weekly' then "DATE_TRUNC('week', created_at)"
                 when 'monthly' then "DATE_TRUNC('month', created_at)"
                 else "DATE_TRUNC('week', created_at)"
                 end

    render json: orders.group(Arel.sql(group_expr)).order(Arel.sql(group_expr))
                       .pluck(Arel.sql("#{group_expr} as period, SUM(total_price), COUNT(*)"))
                       .map { |date, revenue, count| { period: date, revenue: revenue.to_f, orders: count } }
  end

  # GET /analytics/customer-insights
  def customer_insights
    customers = Customer.where(tenant_id: current_tenant_id)
    with_orders = customers.where("total_orders > 0")
    repeat = customers.where("total_orders > 1")

    render json: {
      totalCustomers: customers.count,
      activeCustomers: with_orders.count,
      repeatCustomers: repeat.count,
      avgTicket: (with_orders.average(:total_spent)&.to_f || 0).round(2),
      avgLifetimeValue: (with_orders.sum(:total_spent).to_f / [with_orders.count, 1].max).round(2),
      newVsReturning: { new: customers.where("total_orders <= 1").count, returning: repeat.count },
      churnRate: ((customers.where("last_order_date < ?", 30.days.ago).count.to_f / [customers.count, 1].max) * 100).round(2)
    }
  end

  # GET /analytics/cross-sell-opportunities
  def cross_sell_opportunities
    orders = Order.where(tenant_id: current_tenant_id, status: :delivered).includes(:order_items).limit(500)

    pairs = {}
    orders.each do |order|
      product_ids = order.order_items.map(&:product_id).uniq
      product_ids.combination(2).each do |a, b|
        key = [a, b].sort.join('-')
        pairs[key] ||= { products: [a, b].sort, count: 0 }
        pairs[key][:count] += 1
      end
    end

    top_pairs = pairs.values.sort_by { |p| -p[:count] }.first(10)
    render json: top_pairs.map { |p|
      products = Product.where(id: p[:products]).pluck(:id, :name)
      { products: products.map { |id, name| { id: id, name: name } }, count: p[:count] }
    }
  end

  private

  def avg_prep_time(tenant_id)
    orders = Order.where(tenant_id: tenant_id).where.not(preparation_started_at: nil, preparation_completed_at: nil)
    return 0 if orders.empty?
    total = orders.sum { |o| (o.preparation_completed_at - o.preparation_started_at) / 60.0 }
    (total / orders.count).round(1)
  end

  def apply_date_range(scope)
    scope = scope.where("created_at >= ?", params[:startDate]) if params[:startDate].present?
    scope = scope.where("created_at <= ?", params[:endDate]) if params[:endDate].present?
    scope
  end

  def within_range?(date)
    return true unless params[:startDate].present? || params[:endDate].present?
    (params[:startDate].blank? || date >= DateTime.parse(params[:startDate])) &&
    (params[:endDate].blank? || date <= DateTime.parse(params[:endDate]))
  end
end
