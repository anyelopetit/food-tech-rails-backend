require 'swagger_helper'

RSpec.describe 'Api::V1::TenantsController', type: :request do
  path '/api/v1/tenants' do
    get('list tenants') do
      tags 'Tenants'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'

        response(200, 'returns success status') do
          before do
            Tenant.create!(name: 'Test Tenant', subdomain: 'test', schema: 'public')
            run_test!
          end

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    post('create tenant') do
      tags 'Tenants'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :tenant_data, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          subdomain: { type: :string },
          schema: { type: :string }
        },
        required: ['name', 'subdomain']
      }

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'
        let(:tenant_data) { { name: 'New Tenant', subdomain: 'newtenant', schema: 'public' } }

        response(201, 'returns created status') do
          before { run_test! }

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/tenants/subdomain/{subdomain}' do
    parameter name: 'subdomain', in: :path, type: :string, description: 'subdomain'

    get('get tenant by subdomain') do
      tags 'Tenants'
      produces 'application/json'

      context 'when public endpoint is hit' do
        before { Tenant.create!(name: 'Target App', subdomain: 'target', schema: 'public') }
        let(:subdomain) { 'target' }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/tenants/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show tenant') do
      tags 'Tenants'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'
        let(:id) { Tenant.create!(name: 'Target App', subdomain: 'target', schema: 'public').id }

        response(200, 'returns success status') do
          before { run_test! }

          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    patch('update tenant status') do
      tags 'Tenants'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: { isActive: { type: :boolean } }
      }

      context 'when authenticated as superadmin' do
        include_context 'with superadmin'
        let(:id) { Tenant.create!(name: 'Target App', subdomain: 'target', schema: 'public').id }
        let(:update_data) { { isActive: false } }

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
