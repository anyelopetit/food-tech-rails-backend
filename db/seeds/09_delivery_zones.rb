puts "🛵 Processing Delivery Zones..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  dz_data = SeedHelper.read_json(tenant_config['files']['deliveryZones'])
  next unless dz_data

  dz_data.each do |data|
    dz = DeliveryZone.find_or_initialize_by(name: data['name'], tenant_id: tenant.id)
    dz.polygon_coords = data['polygonCoords']
    dz.delivery_fee = data['deliveryFee'] || 0.0
    dz.min_order_amount = data['minOrderAmount']
    dz.estimated_time = data['estimatedTime']
    dz.is_active = data['isActive'].nil? ? true : data['isActive']
    dz.save!
  end
  puts "   ✅ Created/updated #{dz_data.size} delivery zones for #{tenant.name}"
end
