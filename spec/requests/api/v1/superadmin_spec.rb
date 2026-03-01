require 'swagger_helper'

RSpec.describe 'Api::V1::SuperadminController', type: :request do
  path '/api/v1/superadmin/dashboard_stats' do
    get('get superadmin dashboard stats') do
      tags 'Superadmin'
      produces 'application/json'
      security [bearer_auth: []]

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/superadmin/system_stats' do
    get('get system stats') do
      tags 'Superadmin'
      produces 'application/json'
      security [bearer_auth: []]

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/superadmin/impersonate/{userId}' do
    parameter name: 'userId', in: :path, type: :string, description: 'User ID'

    post('impersonate user') do
      tags 'Superadmin'
      produces 'application/json'
      security [bearer_auth: []]

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'
        let(:target) { User.create!(email: 'staff@target.com', password: 'password', role: 'staff') }
        let(:userId) { target.id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end
end
