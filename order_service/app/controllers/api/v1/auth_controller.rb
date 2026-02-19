module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request, raise: false

      # POST /api/v1/auth/login
      def login
        api_key = params[:api_key]

        # Simple API key authentication
        # In production, validate against database
        if valid_api_key?(api_key)
          token = JwtService.encode(user_id: api_key, api_key: api_key)
          render json: {
            token: token,
            token_type: 'Bearer',
            expires_in: JwtService::EXPIRATION_TIME
          }, status: :ok
        else
          render json: { error: 'Invalid API key' }, status: :unauthorized
        end
      end

      private

      def valid_api_key?(api_key)
        # In production, check against database
        # For now, accept any non-empty string (development only)
        return false if api_key.blank?

        # In production:
        # ApiKey.exists?(key: api_key, active: true)
        true
      end
    end
  end
end
