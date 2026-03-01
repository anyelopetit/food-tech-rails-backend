require 'swagger_helper'

RSpec.describe 'Api::V1::AnalyticsController', type: :request do
  path '/api/v1/analytics/dashboard/summary' do
    get('get dashboard summary') do
      tags 'Analytics'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :startDate, in: :query, type: :string, required: false
      parameter name: :endDate, in: :query, type: :string, required: false

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'

        response(200, 'returns success status') do
          before do
            Order.create!(order_number: '123', status: 'delivered', total_price: 15, subtotal: 10, order_type: 'dine_in', tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/analytics/sales/chart' do
    get('get sales chart data') do
      tags 'Analytics'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :startDate, in: :query, type: :string, required: false
      parameter name: :endDate, in: :query, type: :string, required: false
      parameter name: :interval, in: :query, type: :string, required: false

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'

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
