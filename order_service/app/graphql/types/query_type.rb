module Types
  class QueryType < Types::BaseObject
    description "The query root of this schema"

    field :orders, [Types::OrderType], null: false do
      argument :customer_id, String, required: false
      argument :status, String, required: false
      argument :limit, Integer, required: false, default_value: 20
      argument :offset, Integer, required: false, default_value: 0
    end

    field :order, Types::OrderType, null: true do
      argument :id, ID, required: true
    end

    def orders(customer_id: nil, status: nil, limit: 20, offset: 0)
      orders = Order.all
      orders = orders.by_customer(customer_id) if customer_id.present?
      orders = orders.by_status(status) if status.present?
      orders.limit(limit).offset(offset)
    end

    def order(id:)
      Order.find_by(id: id)
    end
  end
end
