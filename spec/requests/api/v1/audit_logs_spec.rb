require 'swagger_helper'

RSpec.describe 'Api::V1::AuditLogsController', type: :request do
  path '/api/v1/audit_logs' do
    get('list audit logs') do
      tags 'Audit Logs'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'

        response(200, 'returns success status') do
          before do
            AuditLog.create!(
              user_id: admin.id,
              action: 'create',
              entity_type: 'product',
              entity_id: '1',
              tenant_id: tenant.id
            )
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end
end
