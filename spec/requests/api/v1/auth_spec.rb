require 'swagger_helper'

RSpec.describe 'Api::V1::AuthController', type: :request do
  path '/api/v1/auth/login' do
    post('login tenant or user') do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :login_data, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string },
          subdomain: { type: :string }
        },
        required: [ 'email', 'password' ]
      }

      context 'when the parameters are valid and tenant is provided' do
        let(:tenant) { Tenant.create!(name: 'Test', subdomain: 'test', schema: 'public') }
        let(:user) { User.create!(email: 'user@test.com', password: 'password', role: 'staff', tenant_id: tenant.id) }
        let(:login_data) { { email: user.email, password: 'password', subdomain: tenant.subdomain } }

        response(200, 'returns success status') do
          before { run_test! }
          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/auth/register' do
    post('register user') do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :'X-Tenant-Subdomain', in: :header, type: :string, required: true
      parameter name: :register_data, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string },
          firstName: { type: :string },
          lastName: { type: :string },
          phone: { type: :string },
          role: { type: :string }
        },
        required: [ 'email', 'password', 'firstName' ]
      }

      context 'when the parameters are valid' do
        include_context 'with active tenant context'
        let(:register_data) { { email: 'new@test.com', password: 'password', firstName: 'New' } }

        response(201, 'returns created status') do
          before { run_test! }
          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/auth/superadmin/login' do
    post('login superadmin') do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :login_data, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string }
        },
        required: [ 'email', 'password' ]
      }

      context 'when the superadmin credentials are valid' do
        let(:superadmin) { User.create!(email: 'super@admin.com', password: 'password', role: 'superadmin') }
        let(:login_data) { { email: superadmin.email, password: 'password' } }

        response(200, 'returns success status') do
          before { run_test! }
          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end
  end

  path '/api/v1/auth/profile' do
    get('get profile') do
      tags 'Auth'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'

        response(200, 'returns success status') do
          before { run_test! }
          it 'returns status 200' do
            expect(response).to have_http_status(:success)
          end
        end
      end
    end

    put('update profile') do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :update_data, in: :body, schema: {
        type: :object,
        properties: {
          firstName: { type: :string },
          lastName: { type: :string }
        }
      }

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:update_data) { { firstName: 'Updated' } }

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
