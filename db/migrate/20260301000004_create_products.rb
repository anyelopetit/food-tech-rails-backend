class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, default: 0
      t.decimal :cost, precision: 10, scale: 2, default: 0
      t.text :image
      t.text :tags, array: true, default: []
      t.integer :stock, default: 0
      t.boolean :is_visible, default: true
      t.boolean :is_available, default: true
      t.text :instructions
      t.integer :preparation_time
      t.integer :servings
      t.integer :min_stock, default: 0
      t.integer :max_stock, default: 0
      t.integer :station
      t.references :category, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :products, [:name, :tenant_id], unique: true
  end
end
