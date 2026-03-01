class CreateRecipeRawMaterials < ActiveRecord::Migration[7.1]
  def change
    create_table :recipe_raw_materials, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.float :quantity, null: false
      t.text :notes
      t.references :recipe, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :raw_material, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :recipe_raw_materials, [:recipe_id, :raw_material_id], unique: true, name: 'idx_recipe_raw_materials_unique'
  end
end
