require 'swagger_helper'

RSpec.describe 'Api::V1::NotificationSettingsController', type: :request do
  path '/api/v1/notification_settings' do
    get('get notification settings for current user') do
      tags 'Notification Settings'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            NotificationSetting.create!(
              user_id: user.id,
              tenant_id: tenant.id,
              order_updates: true,
              stock_alerts: false,
              daily_reports: true,
              promotions: false
            )
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update notification settings') do
      tags 'Notification Settings'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :settings_data, in: :body, schema: {
        type: :object,
        properties: {
          orderUpdates: { type: :boolean },
          stockAlerts: { type: :boolean },
          dailyReports: { type: :boolean },
          promotions: { type: :boolean }
        }
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:settings_data) { { orderUpdates: false } }

        response(200, 'returns success status') do
          before do
            NotificationSetting.create!(
              user_id: user.id,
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
