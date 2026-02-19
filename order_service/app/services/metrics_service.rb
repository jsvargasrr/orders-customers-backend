class MetricsService
  class << self
    def increment_counter(name, value: 1, tags: {})
      # In production, integrate with Prometheus, StatsD, etc.
      Rails.logger.info({
        type: 'metric',
        metric_type: 'counter',
        name: name,
        value: value,
        tags: tags,
        timestamp: Time.current.utc.iso8601
      }.to_json)
    end

    def record_histogram(name, value, tags: {})
      Rails.logger.info({
        type: 'metric',
        metric_type: 'histogram',
        name: name,
        value: value,
        tags: tags,
        timestamp: Time.current.utc.iso8601
      }.to_json)
    end

    def record_gauge(name, value, tags: {})
      Rails.logger.info({
        type: 'metric',
        metric_type: 'gauge',
        name: name,
        value: value,
        tags: tags,
        timestamp: Time.current.utc.iso8601
      }.to_json)
    end

    # Convenience methods
    def record_request_duration(endpoint, duration_ms, status:)
      record_histogram('http_request_duration_ms', duration_ms, tags: {
        endpoint: endpoint,
        status: status
      })
    end

    def increment_request_count(endpoint, status:)
      increment_counter('http_requests_total', tags: {
        endpoint: endpoint,
        status: status
      })
    end

    def record_customer_service_call(duration_ms, success:)
      record_histogram('customer_service_call_duration_ms', duration_ms, tags: {
        success: success
      })
      increment_counter('customer_service_calls_total', tags: {
        success: success
      })
    end

    def record_event_published(event_type, success:)
      increment_counter('events_published_total', tags: {
        event_type: event_type,
        success: success
      })
    end
  end
end
