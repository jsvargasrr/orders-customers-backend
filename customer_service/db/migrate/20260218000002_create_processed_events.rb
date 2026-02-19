class CreateProcessedEvents < ActiveRecord::Migration[7.1]
  def change
    create_table :processed_events, id: :uuid do |t|
      t.string :event_id, null: false, unique: true, index: true
      t.string :event_type, null: false
      t.datetime :processed_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }

      t.timestamps
    end

    add_index :processed_events, :event_id, unique: true
    add_index :processed_events, :event_type
  end
end
