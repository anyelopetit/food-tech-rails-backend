require 'swagger_helper'

RSpec.describe 'Api::V1::PaymentsController', type: :request do
  path '/api/v1/payments' do
    post('create payment') do
      tags 'Payments'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :payment_data, in: :body, schema: {
        type: :object,
        properties: {
          orderId: { type: :string },
          amount: { type: :number },
          method: { type: :string, enum: ['cash', 'card', 'transfer', 'other'] }
        },
        required: ['orderId', 'amount', 'method']
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:order) { Order.create!(order_number: '1', status: 'new_order', total_price: 10, subtotal: 10, order_type: 'dine_in', tenant_id: tenant.id) }
        let(:payment_data) { { orderId: order.id, amount: 10.0, method: 'cash' } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/payments/order/{orderId}' do
    parameter name: 'orderId', in: :path, type: :string, description: 'order id'

    get('get payments by order') do
      tags 'Payments'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when order has payments' do
        include_context 'with authenticated staff'
        let(:order) { Order.create!(order_number: '1', status: 'new_order', total_price: 10, subtotal: 10, order_type: 'dine_in', tenant_id: tenant.id) }
        let(:orderId) { order.id }

        response(200, 'returns success status') do
          before do
            Payment.create!(order_id: orderId, amount: 10.0, payment_method: 'cash')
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
