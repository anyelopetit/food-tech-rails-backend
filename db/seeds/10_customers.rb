puts "👥 Processing Customers..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  customers_data = tenant_config['files']['customers'] ? SeedHelper.read_json(tenant_config['files']['customers']) : []

  if customers_data && customers_data.any?
    customers_data.each do |data|
      customer = Customer.find_or_initialize_by(phone: data['phone'], tenant_id: tenant.id)
      customer.name = data['name']
      customer.email = data['email']
      customer.address = data['address']
      customer.notes = data['notes']
      customer.total_orders = data['totalOrders'] || 0
      customer.total_spent = data['totalSpent'] || 0.0
      customer.save!
    end
    puts "   ✅ Created/updated #{customers_data.size} customers for #{tenant.name}"
  end
end
