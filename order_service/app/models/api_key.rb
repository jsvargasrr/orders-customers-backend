# Model for API keys (for future use)
class ApiKey < ApplicationRecord
  validates :key, presence: true, uniqueness: true
  validates :name, presence: true

  before_create :generate_key

  scope :active, -> { where(active: true) }

  def self.valid?(key)
    active.exists?(key: key)
  end

  private

  def generate_key
    self.key = SecureRandom.hex(32) if key.blank?
  end
end
