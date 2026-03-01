puts "📱 Processing Digital Menu Configs..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  config = DigitalMenuConfig.find_or_initialize_by(tenant_id: tenant.id)
  config.primary_color = '#FF6B35'
  config.secondary_color = '#F7931E'
  config.banner_url = 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=1200'
  config.social_links = {}
  config.is_active = true
  config.save!

  puts "   ✅ Created digital menu config for #{tenant.name}"
end
