require 'swagger_helper'

RSpec.describe 'Api::V1::NotificationsController', type: :request do
  path '/api/v1/notifications' do
    get('list notifications') do
      tags 'Notifications'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            Notification.create!(title: 'New Order', body: 'Order #1', user_id: user.id, tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/notifications/unread/count' do
    get('get unread notifications count') do
      tags 'Notifications'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/notifications/read-all' do
    post('mark all as read') do
      tags 'Notifications'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/notifications/{id}/read' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    patch('mark single notification as read') do
      tags 'Notifications'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when notification exists' do
        include_context 'with authenticated staff'
        let(:id) { Notification.create!(title: 'Alert', body: 'Msg', user_id: user.id, tenant_id: tenant.id).id }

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
