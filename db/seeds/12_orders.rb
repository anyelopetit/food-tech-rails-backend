puts "📦 Processing Orders..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  orders_data = tenant_config['files']['orders'] ? SeedHelper.read_json(tenant_config['files']['orders']) : nil
  next if orders_data.nil? || orders_data.empty?

  customers_data = tenant_config['files']['customers'] ? SeedHelper.read_json(tenant_config['files']['customers']) : nil
  customers_list = customers_data ? customers_data.map { |c| Customer.find_by(phone: c['phone'], tenant_id: tenant.id) } : []

  products_data = tenant_config['files']['products'] ? SeedHelper.read_json(tenant_config['files']['products']) : nil
  products_list = products_data ? products_data.map { |p| Product.find_by(name: p['name'], tenant_id: tenant.id) } : []

  orders_data.each do |data|
    order = Order.find_or_initialize_by(order_number: data['orderNumber'], tenant_id: tenant.id)
    raw_status = data['status'].downcase
    order.status = raw_status == 'new' ? 'new_order' : raw_status
    order.total_price = data['totalPrice']
    order.subtotal = data['subtotal']
    order.tax_amount = data['taxAmount'] || 0.0
    order.delivery_fee = data['deliveryFee'] || 0.0
    order.order_type = data['orderType'].downcase
    order.delivery_address = data['deliveryAddress']
    order.estimated_time = data['estimatedTime']
    order.customer_id = customers_list[data['customerIndex']]&.id
    order.save!

    if data['orderItems']
      data['orderItems'].each do |item|
        product = products_list[item['productIndex']]
        if product
          OrderItem.find_or_create_by!(
            order_id: order.id,
            product_id: product.id
          ) do |oi|
            oi.quantity = item['quantity']
            oi.unit_price = item['unitPrice']
            oi.total_price = item['totalPrice']
            oi.station = item['station']&.downcase || 'grill'
          end
        end
      end
    end
  end
  puts "   ✅ Created/updated #{orders_data.size} orders for #{tenant.name}"
end
