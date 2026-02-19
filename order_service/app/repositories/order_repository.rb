class OrderRepository
  def find_by_customer(customer_id)
    Order.by_customer(customer_id)
  end

  def find_by_status(status)
    Order.by_status(status)
  end

  def find(id)
    Order.find_by(id: id)
  end

  def create(attributes)
    Order.create(attributes)
  end

  def all
    Order.all
  end
end
