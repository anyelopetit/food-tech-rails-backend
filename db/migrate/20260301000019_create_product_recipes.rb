class CreateProductRecipes < ActiveRecord::Migration[7.1]
  def change
    create_table :product_recipes, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.float :quantity, default: 1
      t.text :notes
      t.references :product, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :recipe, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :product_recipes, [:product_id, :recipe_id], unique: true
  end
end
