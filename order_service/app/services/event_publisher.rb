require 'bunny'

class EventPublisher
  EXCHANGE_NAME = 'orders_exchange'
  EXCHANGE_TYPE = 'topic'

  def initialize
    @connection = nil
    @channel = nil
    @exchange = nil
  end

  def publish_order_created(order)
    ensure_connection

    event = build_event('order.created', order)
    routing_key = 'order.created'

    @exchange.publish(
      event.to_json,
      routing_key: routing_key,
      persistent: true,
      timestamp: Time.current.to_i,
      message_id: SecureRandom.uuid
    )

    StructuredLogger.info("Published order.created event", {
      order_id: order.id,
      customer_id: order.customer_id,
      event_type: 'order.created'
    })
    MetricsService.record_event_published('order.created', success: true)
    true
  rescue StandardError => e
    StructuredLogger.error("Failed to publish event", {
      order_id: order.id,
      error: e.message,
      backtrace: e.backtrace.first(5)
    })
    MetricsService.record_event_published('order.created', success: false)
    false
  ensure
    close_connection
  end

  def publish_order_updated(order)
    ensure_connection

    event = build_event('order.updated', order)
    routing_key = 'order.updated'

    @exchange.publish(
      event.to_json,
      routing_key: routing_key,
      persistent: true,
      timestamp: Time.current.to_i,
      message_id: SecureRandom.uuid
    )

    Rails.logger.info("Published order.updated event for order #{order.id}")
    true
  rescue StandardError => e
    Rails.logger.error("Failed to publish event: #{e.message}")
    false
  ensure
    close_connection
  end

  private

  def ensure_connection
    return if @connection&.open?

    @connection = Bunny.new(rabbitmq_url)
    @connection.start

    @channel = @connection.create_channel
    @channel.confirm_select # Enable publisher confirms

    @exchange = @channel.topic(EXCHANGE_NAME, durable: true)
  end

  def build_event(event_type, order)
    {
      event_type: event_type,
      event_version: '1.0',
      timestamp: Time.current.iso8601,
      order_id: order.id,
      customer_id: order.customer_id,
      data: {
        product_name: order.product_name,
        quantity: order.quantity,
        price: order.price.to_s,
        status: order.status,
        order_date: order.order_date.iso8601
      }
    }
  end

  def rabbitmq_url
    ENV.fetch('RABBITMQ_URL', 'amqp://guest:guest@localhost:5672')
  end

  def close_connection
    return unless @connection&.open?

    @channel&.close
    @connection.close
  rescue StandardError => e
    Rails.logger.error("Error closing RabbitMQ connection: #{e.message}")
  end
end
