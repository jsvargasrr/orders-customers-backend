class Customer < ApplicationRecord
  # Validations
  validates :customer_id, presence: true, uniqueness: true
  validates :customer_name, presence: true, length: { minimum: 1, maximum: 255 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :address, presence: true
  validates :orders_count, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  scope :by_customer_id, ->(id) { where(customer_id: id) }

  # Instance methods
  def increment_orders_count!
    increment!(:orders_count)
  end

  def decrement_orders_count!
    decrement!(:orders_count) if orders_count > 0
  end
end
