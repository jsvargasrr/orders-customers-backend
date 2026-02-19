module Types
  class MutationType < Types::BaseObject
    description "The mutation root of this schema"

    field :create_order, Types::OrderType, null: true do
      argument :customer_id, String, required: true
      argument :product_name, String, required: true
      argument :quantity, Integer, required: true
      argument :price, Float, required: true
      argument :status, String, required: false
    end

    def create_order(customer_id:, product_name:, quantity:, price:, status: 'pending')
      service = OrderCreationService.new(
        customer_id: customer_id,
        product_name: product_name,
        quantity: quantity,
        price: price,
        status: status
      )
      
      result = service.call
      result.success? ? result.order : nil
    end
  end
end
