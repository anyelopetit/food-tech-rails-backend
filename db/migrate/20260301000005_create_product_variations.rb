class CreateProductVariations < ActiveRecord::Migration[7.1]
  def change
    create_table :product_variations, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.decimal :price_modifier, precision: 10, scale: 2, default: 0
      t.decimal :cost_modifier, precision: 10, scale: 2, default: 0
      t.boolean :is_default, default: false
      t.references :product, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :product_variations, [:name, :product_id], unique: true
  end
end
