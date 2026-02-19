require 'bunny'
require 'json'

class EventConsumer
  QUEUE_NAME = 'order_events'
  EXCHANGE_NAME = 'orders_exchange'

  def initialize
    @connection = nil
    @channel = nil
    @queue = nil
    @running = false
  end

  def start
    return if @running

    @running = true
    setup_connection
    setup_queue
    consume_messages
  rescue StandardError => e
    Rails.logger.error("EventConsumer error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    stop
  end

  def stop
    @running = false
    @channel&.close
    @connection&.close
  end

  private

  def setup_connection
    @connection = Bunny.new(rabbitmq_url)
    @connection.start
    @channel = @connection.create_channel
    @channel.prefetch(1) # Process one message at a time
  end

  def setup_queue
    exchange = @channel.topic(EXCHANGE_NAME, durable: true)
    @queue = @channel.queue(QUEUE_NAME, durable: true)
    @queue.bind(exchange, routing_key: 'order.created')
    @queue.bind(exchange, routing_key: 'order.updated')
  end

  def consume_messages
    Rails.logger.info("Starting to consume messages from #{QUEUE_NAME}")

    @queue.subscribe(manual_ack: true, block: false) do |delivery_info, properties, payload|
      process_message(delivery_info, properties, payload)
    end
  end

  def process_message(delivery_info, properties, payload)
    start_time = Time.current
    event = JSON.parse(payload)
    event_id = properties.message_id || SecureRandom.uuid

    # Check idempotency
    if ProcessedEvent.already_processed?(event_id)
      StructuredLogger.info("Event already processed, skipping", {
        event_id: event_id,
        event_type: event['event_type']
      })
      @channel.ack(delivery_info.delivery_tag)
      return
    end

    case event['event_type']
    when 'order.created'
      handle_order_created(event, event_id)
    when 'order.updated'
      handle_order_updated(event, event_id)
    else
      StructuredLogger.warn("Unknown event type", {
        event_id: event_id,
        event_type: event['event_type']
      })
    end

    # Mark as processed
    ProcessedEvent.create!(
      event_id: event_id,
      event_type: event['event_type']
    )

    duration = ((Time.current - start_time) * 1000).round(2)
    @channel.ack(delivery_info.delivery_tag)
    
    StructuredLogger.info("Processed event successfully", {
      event_id: event_id,
      event_type: event['event_type'],
      duration_ms: duration
    })
  rescue StandardError => e
    StructuredLogger.error("Error processing message", {
      event_id: event_id,
      error: e.message,
      backtrace: e.backtrace.first(10)
    })
    # Reject and send to DLQ
    @channel.nack(delivery_info.delivery_tag, requeue: false)
  end

  def handle_order_created(event, event_id)
    customer_id = event['customer_id']
    customer = Customer.find_by(customer_id: customer_id)

    if customer
      customer.increment_orders_count!
      StructuredLogger.info("Incremented orders_count", {
        event_id: event_id,
        customer_id: customer_id,
        new_count: customer.orders_count
      })
    else
      StructuredLogger.warn("Customer not found", {
        event_id: event_id,
        customer_id: customer_id
      })
    end
  end

  def handle_order_updated(event, event_id)
    # Handle order updates if needed
    Rails.logger.info("Handled order.updated event #{event_id}")
  end

  def rabbitmq_url
    ENV.fetch('RABBITMQ_URL', 'amqp://guest:guest@localhost:5672')
  end
end
