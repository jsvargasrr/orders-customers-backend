class CreateApiKeys < ActiveRecord::Migration[7.1]
  def change
    create_table :api_keys, id: :uuid do |t|
      t.string :key, null: false, unique: true, index: true
      t.string :name, null: false
      t.boolean :active, default: true, null: false
      t.datetime :last_used_at

      t.timestamps
    end

    add_index :api_keys, :key, unique: true
  end
end
