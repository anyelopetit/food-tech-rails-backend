puts "🕒 Processing Schedules..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  schedule_data = SeedHelper.read_json(tenant_config['files']['schedules'])
  next unless schedule_data

  schedule_data.each do |data|
    # Convert 'DINE_IN' string to integer via the enum or directly mapping.
    # Let's map integer corresponding to the enum in Rails, but Rails enums accept strings.
    # In rails it's dine_in, takeaway, delivery
    schedule_type = data['type'].downcase
    day_of_week = data['dayOfWeek'].downcase

    schedule = Schedule.find_or_initialize_by(
      schedule_type: schedule_type,
      day_of_week: day_of_week,
      tenant_id: tenant.id
    )
    schedule.open_time = data['openTime']
    schedule.close_time = data['closeTime']
    schedule.is_active = data['isActive'].nil? ? true : data['isActive']
    schedule.save!
  end
  puts "   ✅ Created/updated #{schedule_data.size} schedules for #{tenant.name}"
end
