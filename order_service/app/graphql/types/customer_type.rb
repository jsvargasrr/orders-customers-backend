module Types
  class CustomerType < Types::BaseObject
    description "A customer"

    field :id, String, null: false
    field :customer_id, String, null: false
    field :customer_name, String, null: false
    field :email, String, null: true
    field :phone, String, null: true
    field :address, String, null: false
    field :orders_count, Integer, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: true
  end
end
