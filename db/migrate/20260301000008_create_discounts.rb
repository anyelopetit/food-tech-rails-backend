class CreateDiscounts < ActiveRecord::Migration[7.1]
  def change
    create_table :discounts, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.string :code
      t.integer :discount_type, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.decimal :min_order_amount, precision: 10, scale: 2
      t.decimal :max_discount_amount, precision: 10, scale: 2
      t.datetime :start_date
      t.datetime :end_date
      t.integer :usage_limit
      t.integer :usage_count, default: 0
      t.boolean :is_active, default: true
      t.text :applicable_days, array: true, default: []
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :discounts, :code, unique: true, where: "code IS NOT NULL"
  end
end
