class CustomerSerializer
  def initialize(customer)
    @customer = customer
  end

  def as_json(options = {})
    {
      id: @customer.id,
      customer_id: @customer.customer_id,
      customer_name: @customer.customer_name,
      email: @customer.email,
      phone: @customer.phone,
      address: @customer.address,
      orders_count: @customer.orders_count,
      created_at: @customer.created_at.iso8601
    }
  end
end
