class ProcessedEvent < ApplicationRecord
  validates :event_id, presence: true, uniqueness: true
  validates :event_type, presence: true

  scope :by_event_id, ->(id) { where(event_id: id) }

  def self.already_processed?(event_id)
    exists?(event_id: event_id)
  end
end
