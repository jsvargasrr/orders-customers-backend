module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      # Extract token from connection params
      token = request.params[:token] || request.headers['Authorization']&.split(' ')&.last
      
      if token
        decoded = JwtService.decode(token)
        decoded&.dig(:user_id) || reject_unauthorized_connection
      else
        reject_unauthorized_connection
      end
    end
  end
end
