puts "🍽️ Processing Tables..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  # Create some default tables if none exist since there are no tables in the JSON seed
  if RestaurantTable.where(tenant_id: tenant.id).count == 0
    (1..10).each do |i|
      RestaurantTable.create!(
        name: "Mesa #{i}",
        floor: 1,
        seats: 4,
        shape: i.even? ? 'round' : 'rectangular',
        tenant_id: tenant.id
      )
    end
    puts "   ✅ Created 10 default tables for #{tenant.name}"
  end
end
