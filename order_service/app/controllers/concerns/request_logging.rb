module RequestLogging
  extend ActiveSupport::Concern

  included do
    around_action :log_request
  end

  private

  def log_request
    request_id = request.headers['X-Request-ID'] || SecureRandom.uuid
    start_time = Time.current

    StructuredLogger.info('Request started', {
      request_id: request_id,
      method: request.method,
      path: request.path,
      ip: request.remote_ip,
      user_agent: request.user_agent
    })

    response.headers['X-Request-ID'] = request_id

    yield
  ensure
    duration = ((Time.current - start_time) * 1000).round(2)

    StructuredLogger.info('Request completed', {
      request_id: request_id,
      method: request.method,
      path: request.path,
      status: response.status,
      duration_ms: duration
    })
  end
end
