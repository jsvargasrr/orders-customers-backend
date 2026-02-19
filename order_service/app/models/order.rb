class Order < ApplicationRecord
  # Validations
  validates :customer_id, presence: true
  validates :product_name, presence: true, length: { minimum: 1, maximum: 255 }
  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, presence: true, inclusion: { in: %w[pending confirmed shipped delivered cancelled] }

  # Enums
  enum status: {
    pending: 'pending',
    confirmed: 'confirmed',
    shipped: 'shipped',
    delivered: 'delivered',
    cancelled: 'cancelled'
  }

  # Scopes
  scope :by_customer, ->(customer_id) { where(customer_id: customer_id) }
  scope :by_status, ->(status) { where(status: status) }
  scope :recent_first, -> { order(order_date: :desc, created_at: :desc) }
  scope :paginated, ->(page: 1, per_page: 20) {
    page = [page.to_i, 1].max
    per_page = [[per_page.to_i, 100].min, 1].max
    offset((page - 1) * per_page).limit(per_page)
  }

  # Callbacks
  before_validation :set_default_order_date, on: :create

  # Instance methods
  def total_amount
    quantity * price
  end

  def can_be_cancelled?
    pending? || confirmed?
  end

  private

  def set_default_order_date
    self.order_date ||= Time.current
  end
end
