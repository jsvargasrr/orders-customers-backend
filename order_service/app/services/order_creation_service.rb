class OrderCreationService
  attr_reader :order, :errors

  def initialize(params)
    @params = params
    @errors = []
  end

  def call
    validate_customer_exists
    return self if errors.any?

    create_order
    publish_event if order&.persisted?

    self
  end

  def success?
    errors.empty? && order&.persisted?
  end

  private

  attr_reader :params

  def validate_customer_exists
    start_time = Time.current
    customer = CustomerServiceClient.new.get_customer(params[:customer_id])
    duration = ((Time.current - start_time) * 1000).round(2)
    
    MetricsService.record_customer_service_call(duration, success: customer.present?)
    
    unless customer
      @errors << "Customer with ID #{params[:customer_id]} not found"
      return
    end

    @customer_data = customer
  rescue StandardError => e
    StructuredLogger.error("Error validating customer", {
      customer_id: params[:customer_id],
      error: e.message,
      backtrace: e.backtrace.first(5)
    })
    @errors << "Unable to validate customer: #{e.message}"
  end

  def create_order
    @order = Order.new(order_attributes)
    
    unless @order.save
      @errors.concat(@order.errors.full_messages)
    end
  end

  def order_attributes
    params.slice(:customer_id, :product_name, :quantity, :price, :status, :order_date)
          .merge(status: params[:status] || 'pending')
  end

  def publish_event
    EventPublisher.new.publish_order_created(@order)
    
    # Track analytics event
    AnalyticsService.track_order_created(@order)
  rescue StandardError => e
    Rails.logger.error("Failed to publish event: #{e.message}")
    # No fallamos la creación del order si el evento falla
  end
end
