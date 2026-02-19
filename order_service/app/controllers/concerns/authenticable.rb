module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request
  end

  private

  def authenticate_request
    token = extract_token_from_header
    return render_unauthorized('Missing token') unless token

    decoded_token = JwtService.decode(token)
    return render_unauthorized('Invalid token') unless decoded_token

    @current_user_id = decoded_token[:user_id]
  rescue StandardError => e
    Rails.logger.error("Authentication error: #{e.message}")
    render_unauthorized('Authentication failed')
  end

  def extract_token_from_header
    auth_header = request.headers['Authorization']
    return nil unless auth_header

    auth_header.split(' ').last if auth_header.start_with?('Bearer ')
  end

  def render_unauthorized(message)
    render json: { error: message }, status: :unauthorized
  end

  def current_user_id
    @current_user_id
  end
end
