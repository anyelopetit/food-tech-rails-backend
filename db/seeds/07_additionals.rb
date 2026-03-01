puts "➕ Processing Additionals..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  add_data = SeedHelper.read_json(tenant_config['files']['additionals'])
  next unless add_data

  add_data.each do |data|
    add = Additional.find_or_initialize_by(name: data['name'], tenant_id: tenant.id)
    add.price = data['price'] || 0.0
    add.is_available = data['isAvailable'].nil? ? true : data['isAvailable']
    add.save!
  end
  puts "   ✅ Created/updated #{add_data.size} additionals for #{tenant.name}"
end
