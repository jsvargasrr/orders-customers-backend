class ProcessOrderEventJob < ApplicationJob
  queue_as :default

  def perform(event_data)
    event = JSON.parse(event_data)
    event_id = event['message_id'] || SecureRandom.uuid

    # Check idempotency
    return if ProcessedEvent.already_processed?(event_id)

    case event['event_type']
    when 'order.created'
      handle_order_created(event)
    when 'order.updated'
      handle_order_updated(event)
    end

    # Mark as processed
    ProcessedEvent.create!(
      event_id: event_id,
      event_type: event['event_type']
    )
  rescue StandardError => e
    Rails.logger.error("Error in ProcessOrderEventJob: #{e.message}")
    raise # Re-raise to trigger retry
  end

  private

  def handle_order_created(event)
    customer_id = event['customer_id']
    customer = Customer.find_by(customer_id: customer_id)

    if customer
      customer.increment_orders_count!
    else
      Rails.logger.warn("Customer #{customer_id} not found")
    end
  end

  def handle_order_updated(event)
    # Handle if needed
  end
end
