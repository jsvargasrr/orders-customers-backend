module Types
  class OrderType < Types::BaseObject
    description "An order"

    field :id, ID, null: false
    field :customer_id, String, null: false
    field :product_name, String, null: false
    field :quantity, Integer, null: false
    field :price, String, null: false
    field :total_amount, String, null: false
    field :status, String, null: false
    field :order_date, GraphQL::Types::ISO8601DateTime, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    
    field :customer, Types::CustomerType, null: true

    def customer
      # Load customer data from Customer Service
      CustomerServiceClient.new.get_customer(object.customer_id)
    end
  end
end
