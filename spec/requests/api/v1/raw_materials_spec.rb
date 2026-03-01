require 'swagger_helper'

RSpec.describe 'Api::V1::RawMaterialsController', type: :request do
  path '/api/v1/raw_materials' do
    get('list raw materials') do
      tags 'Raw Materials'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            RawMaterial.create!(name: 'Tomato', unit: 'kg', stock: 10, min_stock: 2, tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create raw material') do
      tags 'Raw Materials'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :rm_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          unit: { type: :string },
          stock: { type: :number },
          minStock: { type: :number }
        },
        required: ['name', 'unit']
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:rm_data) { { name: 'Lettuce', unit: 'kg', stock: 5, minStock: 1 } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/raw_materials/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show raw material') do
      tags 'Raw Materials'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when raw material exists' do
        include_context 'with authenticated staff'
        let(:id) { RawMaterial.create!(name: 'Tomato', unit: 'kg', tenant_id: tenant.id).id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update raw material') do
      tags 'Raw Materials'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { stock: { type: :number }, minStock: { type: :number } }
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:id) { RawMaterial.create!(name: 'Tomato', unit: 'kg', tenant_id: tenant.id).id }
        let(:update_data) { { stock: 20 } }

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
