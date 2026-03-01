puts "🥕 Processing Raw Materials..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  rm_data = SeedHelper.read_json(tenant_config['files']['rawMaterials'])
  next unless rm_data

  rm_data.each do |data|
    rm = RawMaterial.find_or_initialize_by(name: data['name'], tenant_id: tenant.id)
    rm.unit = data['unit'] || 'kg'
    rm.stock = data['stock'] || 0.0
    rm.min_stock = data['minStock'] || 0.0
    rm.is_active = data['isActive'].nil? ? true : data['isActive']
    rm.unit_price = data['unitPrice'] || 0.0
    rm.save!
  end
  puts "   ✅ Created/updated #{rm_data.size} raw materials for #{tenant.name}"
end
