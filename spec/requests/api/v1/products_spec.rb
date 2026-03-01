require 'swagger_helper'

RSpec.describe 'Api::V1::ProductsController', type: :request do
  path '/api/v1/products' do
    get('list products') do
      tags 'Products'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :category_id, in: :query, type: :string, required: false

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before do
            cat = Category.create!(name: 'Food', tenant_id: tenant.id)
            Product.create!(name: 'Pizza', price: 10, category_id: cat.id, tenant_id: tenant.id)
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create product') do
      tags 'Products'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :product_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          price: { type: :number },
          categoryId: { type: :string }
        },
        required: ['name', 'price', 'categoryId']
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:cat) { Category.create!(name: 'Food', tenant_id: tenant.id) }
        let(:product_data) { { name: 'Burger', price: 8.5, categoryId: cat.id } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/products/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show product') do
      tags 'Products'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when product exists' do
        include_context 'with authenticated staff'
        let(:cat) { Category.create!(name: 'Food', tenant_id: tenant.id) }
        let(:id) { Product.create!(name: 'Pizza', price: 10, category_id: cat.id, tenant_id: tenant.id).id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update product') do
      tags 'Products'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { name: { type: :string }, price: { type: :number } }
      }

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:cat) { Category.create!(name: 'Food', tenant_id: tenant.id) }
        let(:id) { Product.create!(name: 'Pizza', price: 10, category_id: cat.id, tenant_id: tenant.id).id }
        let(:update_data) { { price: 12.0 } }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    delete('delete product') do
      tags 'Products'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as admin' do
        include_context 'with authenticated admin'
        let(:cat) { Category.create!(name: 'Food', tenant_id: tenant.id) }
        let(:id) { Product.create!(name: 'ToDelete', price: 1, category_id: cat.id, tenant_id: tenant.id).id }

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
