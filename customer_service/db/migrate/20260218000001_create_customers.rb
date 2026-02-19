class CreateCustomers < ActiveRecord::Migration[7.1]
  def change
    enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')

    create_table :customers, id: :uuid do |t|
      t.string :customer_id, null: false, unique: true, index: true
      t.string :customer_name, null: false
      t.string :email, null: false, unique: true, index: true
      t.string :phone
      t.text :address, null: false
      t.integer :orders_count, null: false, default: 0

      t.timestamps
    end

    add_index :customers, :customer_id, unique: true
    add_index :customers, :email, unique: true
  end
end
