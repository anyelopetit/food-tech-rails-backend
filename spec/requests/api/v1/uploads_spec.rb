require 'swagger_helper'

RSpec.describe 'Api::V1::UploadsController', type: :request do
  path '/api/v1/uploads/image' do
    post('upload image') do
      tags 'Uploads'
      consumes 'multipart/form-data'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :file, in: :formData, type: :file, required: true

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:file) { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/test.jpg'), 'image/jpeg') }

        response(201, 'returns created status') do
          before do
            allow(S3UploadService).to receive(:upload_to_s3).and_return('https://s3.amazonaws.com/test.jpg')
            run_test!
          end

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end

  path '/api/v1/uploads/banner' do
    post('upload banner') do
      tags 'Uploads'
      consumes 'multipart/form-data'
      produces 'application/json'
      security [bearer_auth: [], tenant_header: []]
      parameter name: :file, in: :formData, type: :file, required: true

      context 'when authenticated as staff' do
        include_context 'with authenticated staff'
        let(:file) { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/test.jpg'), 'image/jpeg') }

        response(201, 'returns created status') do
          before do
            allow(S3UploadService).to receive(:upload_to_s3).and_return('https://s3.amazonaws.com/test-banner.jpg')
            run_test!
          end

          it 'returns status 201' do
            expect(response).to have_http_status(:created)
          end
        end
      end
    end
  end
end
