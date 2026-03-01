RSpec.shared_context 'with active tenant context' do
  let(:tenant) do
    Tenant.find_or_create_by!(subdomain: 'test-api') do |t|
      t.name = 'Test Tenant'
      t.schema = 'public'
      t.is_active = true
    end
  end
  let(:'X-Tenant-Subdomain') { tenant.subdomain }
end

RSpec.shared_context 'with authenticated staff' do
  include_context 'with active tenant context'

  let(:user) do
    User.find_or_create_by!(email: 'staff@test.com') do |u|
      u.first_name = 'Staff'
      u.last_name = 'Member'
      u.password = 'password123'
      u.role = 'staff'
      u.tenant_id = tenant.id
    end
  end
  let(:token) { JwtHelper.encode({ sub: user.id, email: user.email, role: user.role, tenantId: tenant.id }) }
  let(:Authorization) { "Bearer #{token}" }
end

RSpec.shared_context 'with authenticated admin' do
  include_context 'with active tenant context'

  let(:admin) do
    User.find_or_create_by!(email: 'admin@test.com') do |u|
      u.first_name = 'Admin'
      u.last_name = 'User'
      u.password = 'password123'
      u.role = 'admin'
      u.tenant_id = tenant.id
    end
  end
  let(:token) { JwtHelper.encode({ sub: admin.id, email: admin.email, role: admin.role, tenantId: tenant.id }) }
  let(:Authorization) { "Bearer #{token}" }
end

RSpec.shared_context 'with superadmin' do
  let(:superadmin) do
    User.find_or_create_by!(email: 'superadmin@test.com') do |u|
      u.first_name = 'Super'
      u.last_name = 'Admin'
      u.password = 'password123'
      u.role = 'superadmin'
    end
  end
  let(:token) { JwtHelper.encode({ sub: superadmin.id, email: superadmin.email, role: superadmin.role }) }
  let(:Authorization) { "Bearer #{token}" }
end
