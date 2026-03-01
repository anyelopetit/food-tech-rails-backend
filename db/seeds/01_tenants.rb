puts "🏢 Processing Tenants..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  next unless tenant_data

  tenant = Tenant.find_or_initialize_by(subdomain: tenant_data['subdomain'])
  tenant.update!(
    name: tenant_data['name'],
    schema: tenant_data['schema'] || 'public',
    is_active: tenant_data['isActive'].nil? ? true : tenant_data['isActive'],
    address: tenant_data['address'],
    phone: tenant_data['phone'],
    email: tenant_data['email'],
    logo: tenant_data['logo'],
    description: tenant_data['description']
  )
  puts "   ✅ Tenant created/updated: #{tenant.name}"
end
