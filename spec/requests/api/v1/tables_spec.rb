require 'swagger_helper'

RSpec.describe 'Api::V1::TablesController', type: :request do
  path '/api/v1/tables' do
    get('list tables') do
      tags 'Tables'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            RestaurantTable.create!(name: 'T1', floor: 1, seats: 4, shape: 'round', tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create table') do
      tags 'Tables'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :table_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          floor: { type: :integer },
          seats: { type: :integer },
          shape: { type: :string }
        },
        required: ['name']
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:table_data) { { name: 'T2', floor: 1, seats: 2, shape: 'square' } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/tables/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    put('update table') do
      tags 'Tables'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { seats: { type: :integer } }
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:id) { RestaurantTable.create!(name: 'T1', floor: 1, seats: 4, shape: 'round', tenant_id: tenant.id).id }
        let(:update_data) { { seats: 6 } }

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
