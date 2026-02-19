require 'swagger_helper'

RSpec.describe 'Auth API', type: :request do
  path '/api/v1/auth/login' do
    post 'Login' do
      tags 'Authentication'
      description 'Authenticate with API key and receive JWT token'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :api_key, in: :body, schema: {
        type: :object,
        properties: {
          api_key: { type: :string }
        },
        required: ['api_key']
      }

      response '200', 'Login successful' do
        schema type: :object,
          properties: {
            token: { type: :string },
            token_type: { type: :string },
            expires_in: { type: :integer }
          }

        let(:api_key) { { api_key: 'valid-key' } }
        run_test!
      end

      response '401', 'Invalid API key' do
        let(:api_key) { { api_key: '' } }
        run_test!
      end
    end
  end
end
