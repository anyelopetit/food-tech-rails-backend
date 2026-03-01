require 'swagger_helper'

RSpec.describe 'Api::V1::DigitalMenuController', type: :request do
  path '/api/v1/digital_menu/config' do
    get('get digital menu config') do
      tags 'Digital Menu'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            DigitalMenuConfig.create!(tenant_id: tenant.id, primary_color: '#000000', secondary_color: '#ffffff', social_links: {})
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update digital menu config') do
      tags 'Digital Menu'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :config_data, in: :body, schema: {
        type: :object,
        properties: {
          primaryColor: { type: :string },
          secondaryColor: { type: :string },
          bannerUrl: { type: :string },
          isActive: { type: :boolean },
          socialLinks: { type: :object }
        }
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:config_data) { { primaryColor: '#AA0000' } }

        response(200, 'returns success status') do
          before do
            DigitalMenuConfig.create!(tenant_id: tenant.id, primary_color: '#000000', secondary_color: '#ffffff', social_links: {})
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/digital_menu/public_config/{subdomain}' do
    parameter name: 'subdomain', in: :path, type: :string, description: 'subdomain'

    get('get public config by subdomain') do
      tags 'Digital Menu'
      produces 'application/json'

      context 'when public endpoint is hit' do
        before do
          t = Tenant.create!(name: 'Test', subdomain: 'testsub', schema: 'public')
          DigitalMenuConfig.create!(tenant_id: t.id, primary_color: '#000000', secondary_color: '#ffffff', social_links: {})
        end
        let(:subdomain) { 'testsub' }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/digital_menu/create_order' do
    post('create public order') do
      tags 'Digital Menu'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :'X-Tenant-Subdomain', in: :header, type: :string, required: true
      parameter name: :order_data, in: :body, schema: {
        type: :object,
        properties: {
          customerName: { type: :string },
          customerPhone: { type: :string },
          items: {
            type: :array,
            items: {
              type: :object,
              properties: {
                productId: { type: :string },
                quantity: { type: :integer },
                notes: { type: :string }
              }
            }
          }
        },
        required: ['customerName', 'customerPhone', 'items']
      }

      context 'when parameters are valid' do
        include_context 'with active tenant context'
        let(:cat) { Category.create!(name: 'Food', tenant_id: tenant.id) }
        let(:prod) { Product.create!(name: 'Burger', price: 10, category_id: cat.id, tenant_id: tenant.id) }
        let(:order_data) { { customerName: 'Jane', customerPhone: '1111', items: [{ productId: prod.id, quantity: 1 }] } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end
end
