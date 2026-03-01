class CreateDeliveryZones < ActiveRecord::Migration[7.1]
  def change
    create_table :delivery_zones, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.jsonb :polygon_coords
      t.decimal :delivery_fee, precision: 10, scale: 2, default: 0
      t.decimal :min_order_amount, precision: 10, scale: 2
      t.integer :estimated_time
      t.boolean :is_active, default: true
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :delivery_zones, [:name, :tenant_id], unique: true
  end
end
