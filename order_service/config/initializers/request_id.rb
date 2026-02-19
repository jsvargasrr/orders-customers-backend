# Generate unique request ID for each request
Rails.application.config.middleware.insert_before Rack::Runtime, Rack::RequestId

module Rack
  class RequestId
    def initialize(app)
      @app = app
    end

    def call(env)
      request_id = env['HTTP_X_REQUEST_ID'] || SecureRandom.uuid
      env['HTTP_X_REQUEST_ID'] = request_id
      
      status, headers, response = @app.call(env)
      headers['X-Request-ID'] = request_id
      
      [status, headers, response]
    end
  end
end
