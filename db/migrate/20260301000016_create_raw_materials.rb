class CreateRawMaterials < ActiveRecord::Migration[7.1]
  def change
    create_table :raw_materials, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.string :unit
      t.float :stock, default: 0
      t.float :min_stock, default: 0
      t.boolean :is_active, default: true
      t.decimal :unit_price, precision: 10, scale: 2, default: 0
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :raw_materials, [:name, :tenant_id], unique: true
  end
end
