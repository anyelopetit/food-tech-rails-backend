require 'swagger_helper'

RSpec.describe 'Api::V1::CustomersController', type: :request do
  path '/api/v1/customers' do
    get('list customers') do
      tags 'Customers'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :search, in: :query, type: :string, required: false

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            Customer.create!(name: 'John', phone: '12345678', tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create customer') do
      tags 'Customers'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :customer_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          phone: { type: :string },
          email: { type: :string }
        },
        required: ['name', 'phone']
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:customer_data) { { name: 'Jane', phone: '98765432' } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/customers/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show customer') do
      tags 'Customers'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when customer exists' do
        include_context 'with authenticated staff'
        let(:id) { Customer.create!(name: 'John', phone: '1234', tenant_id: tenant.id).id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update customer') do
      tags 'Customers'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { name: { type: :string } }
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:id) { Customer.create!(name: 'ToUpdate', phone: '555', tenant_id: tenant.id).id }
        let(:update_data) { { name: 'Updated Name' } }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/customers/phone/{phone}' do
    parameter name: 'phone', in: :path, type: :string, description: 'phone number'

    get('show customer by phone') do
      tags 'Customers'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when customer is found' do
        include_context 'with authenticated staff'
        before { Customer.create!(name: 'Phoney', phone: '8888', tenant_id: tenant.id) }
        let(:phone) { '8888' }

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
