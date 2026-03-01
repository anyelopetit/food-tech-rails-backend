class CreateOrderStatusHistories < ActiveRecord::Migration[7.1]
  def change
    create_table :order_status_histories, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.references :order, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.integer :status, null: false
      t.datetime :timestamp, default: -> { "CURRENT_TIMESTAMP" }
      t.text :notes

      t.timestamps
    end
  end
end
