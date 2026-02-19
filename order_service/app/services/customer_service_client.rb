require 'faraday'
require 'faraday/retry'

class CustomerServiceClient
  TIMEOUT = 5
  MAX_RETRIES = 3

  def initialize
    @base_url = ENV.fetch('CUSTOMER_SERVICE_URL', 'http://localhost:3001')
    @timeout = ENV.fetch('CUSTOMER_SERVICE_TIMEOUT', TIMEOUT).to_i
    @circuit_breaker = CircuitBreaker.new
  end

  def get_customer(customer_id)
    return nil if customer_id.blank?

    # Check cache first
    cached_customer = CustomerCacheService.new.get(customer_id)
    return cached_customer if cached_customer

    # Check circuit breaker
    unless @circuit_breaker.call_allowed?
      Rails.logger.warn("Circuit breaker is open for Customer Service")
      return nil
    end

    response = make_request(customer_id)
    
    if response.success?
      customer = JSON.parse(response.body)
      # Cache the result
      CustomerCacheService.new.set(customer_id, customer)
      @circuit_breaker.record_success
      customer
    else
      handle_error(response.status)
      nil
    end
  rescue Faraday::TimeoutError, Faraday::ConnectionFailed => e
    Rails.logger.error("Customer Service timeout/connection error: #{e.message}")
    @circuit_breaker.record_failure
    nil
  rescue StandardError => e
    Rails.logger.error("Customer Service error: #{e.message}")
    @circuit_breaker.record_failure
    nil
  end

  def health_check
    response = connection.get('/health')
    response.success?
  rescue StandardError
    false
  end

  private

  def make_request(customer_id)
    connection.get("/api/v1/customers/#{customer_id}")
  end

  def connection
    @connection ||= Faraday.new(url: @base_url) do |conn|
      conn.request :json
      conn.response :json, content_type: /\bjson$/
      conn.adapter Faraday.default_adapter
      conn.options.timeout = @timeout
      conn.options.open_timeout = 2

      # Retry middleware
      conn.request :retry, {
        max: MAX_RETRIES,
        interval: 0.5,
        backoff_factor: 2,
        retry_statuses: [500, 502, 503, 504],
        methods: [:get]
      }
    end
  end

  def handle_error(status)
    case status
    when 404
      Rails.logger.info("Customer not found")
    when 500..599
      Rails.logger.error("Customer Service server error: #{status}")
      @circuit_breaker.record_failure
    else
      Rails.logger.error("Customer Service unexpected error: #{status}")
      @circuit_breaker.record_failure
    end
  end
end
