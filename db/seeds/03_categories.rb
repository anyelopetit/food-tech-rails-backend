puts "📁 Processing Categories..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  categories_data = SeedHelper.read_json(tenant_config['files']['categories'])
  next unless categories_data

  categories_data.each do |cat_data|
    cat = Category.find_or_initialize_by(name: cat_data['name'], tenant_id: tenant.id)
    cat.description = cat_data['description']
    cat.image = cat_data['image']
    cat.order = cat_data['order']
    cat.is_visible = cat_data['isVisible'].nil? ? true : cat_data['isVisible']
    cat.station = cat_data['station'] ? cat_data['station'].downcase : 'grill'
    cat.save!
  end
  puts "   ✅ Created/updated #{categories_data.size} categories for #{tenant.name}"
end
