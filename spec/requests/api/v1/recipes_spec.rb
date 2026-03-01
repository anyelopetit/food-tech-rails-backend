require 'swagger_helper'

RSpec.describe 'Api::V1::RecipesController', type: :request do
  path '/api/v1/recipes' do
    get('list recipes') do
      tags 'Recipes'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            Recipe.create!(name: 'Pizza Dough', tenant_id: tenant.id, station: 'kitchen')
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create recipe') do
      tags 'Recipes'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :recipe_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          instructions: { type: :string },
          station: { type: :string },
          rawMaterials: {
            type: :array,
            items: {
              type: :object,
              properties: { rawMaterialId: { type: :string }, quantity: { type: :number } }
            }
          }
        },
        required: ['name', 'station']
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:rm) { RawMaterial.create!(name: 'Flour', unit: 'kg', tenant_id: tenant.id) }
        let(:recipe_data) { { name: 'Dough', station: 'kitchen', rawMaterials: [{ rawMaterialId: rm.id, quantity: 1 }] } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/recipes/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show recipe') do
      tags 'Recipes'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when recipe exists' do
        include_context 'with authenticated staff'
        let(:id) { Recipe.create!(name: 'Dough', station: 'kitchen', tenant_id: tenant.id).id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update recipe') do
      tags 'Recipes'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { instructions: { type: :string } }
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:id) { Recipe.create!(name: 'Dough', station: 'kitchen', tenant_id: tenant.id).id }
        let(:update_data) { { instructions: 'Mix well' } }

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
