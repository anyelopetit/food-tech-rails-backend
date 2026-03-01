puts "👥 Processing Users..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  users_data = SeedHelper.read_json(tenant_config['files']['users'])
  next unless users_data

  users_data.each do |user_data|
    user = User.find_or_initialize_by(email: user_data['email'], tenant_id: tenant.id)
    user.password = user_data['password'] || 'password123'
    user.first_name = user_data['firstName']
    user.last_name = user_data['lastName']
    user.role = user_data['role'] ? user_data['role'].downcase : 'staff'
    user.is_active = user_data['isActive'].nil? ? true : user_data['isActive']
    user.save!
  end
  puts "   ✅ Created/updated #{users_data.size} users for #{tenant.name}"
end
