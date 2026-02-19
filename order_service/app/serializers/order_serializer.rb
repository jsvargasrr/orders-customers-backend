class OrderSerializer
  def initialize(order)
    @order = order
  end

  def as_json(options = {})
    {
      id: @order.id,
      customer_id: @order.customer_id,
      product_name: @order.product_name,
      quantity: @order.quantity,
      price: @order.price.to_s,
      total_amount: @order.total_amount.to_s,
      status: @order.status,
      order_date: @order.order_date.iso8601,
      created_at: @order.created_at.iso8601,
      updated_at: @order.updated_at.iso8601
    }.merge(customer_data(options))
  end

  private

  def customer_data(options)
    return {} unless options[:include_customer]

    customer = CustomerServiceClient.new.get_customer(@order.customer_id)
    return {} unless customer

    {
      customer: {
        name: customer['customer_name'],
        address: customer['address'],
        orders_count: customer['orders_count']
      }
    }
  end
end
