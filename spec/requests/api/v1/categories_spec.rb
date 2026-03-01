require 'swagger_helper'

RSpec.describe 'Api::V1::CategoriesController', type: :request do
  path '/api/v1/categories' do
    get('list categories') do
      tags 'Categories'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            Category.create!(name: 'Test Cat', tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create category') do
      tags 'Categories'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :category_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          description: { type: :string },
          station: { type: :string, enum: ['grill', 'fryer', 'salad', 'drinks', 'pizza', 'kitchen', 'bar'] }
        },
        required: ['name']
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:category_data) { { name: 'New Category', station: 'kitchen' } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/categories/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show category') do
      tags 'Categories'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when category exists' do
        include_context 'with authenticated staff'
        let(:id) { Category.create!(name: 'Test', tenant_id: tenant.id).id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update category') do
      tags 'Categories'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { name: { type: :string } }
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:id) { Category.create!(name: 'Test', tenant_id: tenant.id).id }
        let(:update_data) { { name: 'Updated Name' } }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    delete('delete category') do
      tags 'Categories'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:id) { Category.create!(name: 'ToDelete', tenant_id: tenant.id).id }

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
