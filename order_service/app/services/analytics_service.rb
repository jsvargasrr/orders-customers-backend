class AnalyticsService
  class << self
    def track_event(event_name, properties = {})
      return unless FeatureFlags.enabled?(Features::ANALYTICS_ENABLED)

      event_data = {
        event_name: event_name,
        properties: properties,
        timestamp: Time.current.utc.iso8601,
        user_id: properties[:user_id],
        session_id: properties[:session_id]
      }

      # In production, send to analytics service (Segment, Mixpanel, etc.)
      # For now, log it
      StructuredLogger.info("Analytics event", event_data)

      # Example: Send to external service
      # Analytics.track(user_id: properties[:user_id], event: event_name, properties: properties)
    end

    def track_order_created(order)
      track_event('order_created', {
        order_id: order.id,
        customer_id: order.customer_id,
        product_name: order.product_name,
        quantity: order.quantity,
        price: order.price.to_f,
        total_amount: order.total_amount.to_f,
        status: order.status
      })
    end

    def track_order_viewed(order_id, customer_id)
      track_event('order_viewed', {
        order_id: order_id,
        customer_id: customer_id
      })
    end

    def track_api_call(endpoint, duration_ms, status)
      track_event('api_call', {
        endpoint: endpoint,
        duration_ms: duration_ms,
        status: status
      })
    end
  end
end
