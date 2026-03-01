class CreateOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :orders, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :order_number, null: false
      t.integer :status, default: 0, null: false
      t.decimal :total_price, precision: 10, scale: 2, default: 0
      t.decimal :subtotal, precision: 10, scale: 2, default: 0
      t.decimal :tax_amount, precision: 10, scale: 2, default: 0
      t.decimal :discount_amount, precision: 10, scale: 2, default: 0
      t.decimal :delivery_fee, precision: 10, scale: 2, default: 0
      t.integer :order_type, default: 0, null: false
      t.text :delivery_address
      t.text :notes
      t.integer :estimated_time
      t.datetime :preparation_started_at
      t.datetime :preparation_completed_at
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :customer, type: :uuid, foreign_key: { on_delete: :nullify }
      t.references :table, type: :uuid, foreign_key: { on_delete: :nullify }
      t.uuid :delivery_user_id
      t.references :discount, type: :uuid, foreign_key: { on_delete: :nullify }

      t.timestamps
    end

    add_index :orders, :order_number, unique: true
    add_foreign_key :orders, :users, column: :delivery_user_id
  end
end
