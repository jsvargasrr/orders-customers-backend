# Rate limiting configuration
Rack::Attack.enabled = Rails.env.production? || ENV['ENABLE_RATE_LIMITING'] == 'true'

# Rate limit by IP
Rack::Attack.throttle('req/ip', limit: ENV.fetch('RATE_LIMIT_PER_MINUTE', 100).to_i, period: 1.minute) do |req|
  req.ip unless req.path.start_with?('/health', '/ready')
end

# Rate limit by customer_id for order creation
Rack::Attack.throttle('orders/customer', limit: ENV.fetch('RATE_LIMIT_PER_CUSTOMER', 50).to_i, period: 1.minute) do |req|
  if req.post? && req.path == '/api/v1/orders'
    req.params.dig('order', 'customer_id')
  end
end

# Custom response for throttled requests
Rack::Attack.throttled_response = lambda do |env|
  retry_after = (env['rack.attack.match_data'] || {})[:period]
  [
    429,
    {
      'Content-Type' => 'application/json',
      'Retry-After' => retry_after.to_s
    },
    [{ error: 'Rate limit exceeded. Please try again later.' }.to_json]
  ]
end
