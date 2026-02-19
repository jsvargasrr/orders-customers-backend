require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s

  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Customer Service API V1',
        version: 'v1',
        description: 'API documentation for Customer Service microservice'
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3001',
          variables: {
            defaultHost: {
              default: 'localhost:3001'
            }
          }
        }
      ]
    }
  }

  config.openapi_format = :yaml
end
