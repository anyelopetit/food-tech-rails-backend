class CreateOrderItemAdditionals < ActiveRecord::Migration[7.1]
  def change
    create_table :order_item_additionals, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.integer :quantity, default: 1
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.decimal :total_price, precision: 10, scale: 2, null: false
      t.references :order_item, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :additional, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end
  end
end
