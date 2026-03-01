require 'swagger_helper'

RSpec.describe 'Api::V1::OrdersController', type: :request do
  path '/api/v1/orders' do
    get('list orders') do
      tags 'Orders'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :status, in: :query, type: :string, required: false
      parameter name: :type, in: :query, type: :string, required: false

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            Order.create!(order_number: '1', status: 'new_order', total_price: 10, subtotal: 10, order_type: 'takeaway', tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create order') do
      tags 'Orders'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :order_data, in: :body, schema: {
        type: :object,
        properties: {
          orderType: { type: :string, enum: ['dine_in', 'takeaway', 'delivery'] },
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
          },
          subtotal: { type: :number },
          taxAmount: { type: :number },
          totalPrice: { type: :number }
        },
        required: ['orderType', 'items', 'totalPrice']
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:cat) { Category.create!(name: 'Food', tenant_id: tenant.id) }
        let(:prod) { Product.create!(name: 'Burger', price: 10, category_id: cat.id, tenant_id: tenant.id) }
        let(:order_data) { { orderType: 'takeaway', items: [{ productId: prod.id, quantity: 1 }], subtotal: 10, taxAmount: 0, totalPrice: 10 } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/orders/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show order') do
      tags 'Orders'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when order exists' do
        include_context 'with authenticated staff'
        let(:id) { Order.create!(order_number: '1', status: 'new_order', total_price: 10, subtotal: 10, order_type: 'dine_in', tenant_id: tenant.id).id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    patch('update order status') do
      tags 'Orders'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { status: { type: :string } }
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:id) { Order.create!(order_number: '1', status: 'new_order', total_price: 10, subtotal: 10, order_type: 'dine_in', tenant_id: tenant.id).id }
        let(:update_data) { { status: 'preparing' } }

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
