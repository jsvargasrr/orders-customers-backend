require 'jwt'

class JwtService
  SECRET_KEY = ENV.fetch('JWT_SECRET', 'your-secret-key-change-in-production')
  ALGORITHM = 'HS256'
  EXPIRATION_TIME = ENV.fetch('JWT_EXPIRATION', 900).to_i # 15 minutes default

  class << self
    def encode(payload, exp = EXPIRATION_TIME.seconds.from_now)
      payload[:exp] = exp.to_i
      JWT.encode(payload, SECRET_KEY, ALGORITHM)
    end

    def decode(token)
      decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: ALGORITHM })
      HashWithIndifferentAccess.new(decoded[0])
    rescue JWT::DecodeError => e
      Rails.logger.error("JWT decode error: #{e.message}")
      nil
    rescue JWT::ExpiredSignature => e
      Rails.logger.error("JWT expired: #{e.message}")
      nil
    end

    def valid?(token)
      decode(token).present?
    end
  end
end
