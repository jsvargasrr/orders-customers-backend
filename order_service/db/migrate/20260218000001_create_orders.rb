class CreateOrders < ActiveRecord::Migration[7.1]
  def change
    enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')

    create_table :orders, id: :uuid do |t|
      t.string :customer_id, null: false, index: true
      t.string :product_name, null: false
      t.integer :quantity, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: 'pending'
      t.datetime :order_date, null: false, default: -> { 'CURRENT_TIMESTAMP' }

      t.timestamps
    end

    add_index :orders, [:customer_id, :order_date], name: 'index_orders_on_customer_id_and_order_date'
    add_index :orders, :status
    add_index :orders, :order_date

    add_check_constraint :orders, 'quantity > 0', name: 'check_quantity_positive'
    add_check_constraint :orders, 'price >= 0', name: 'check_price_non_negative'
  end
end
