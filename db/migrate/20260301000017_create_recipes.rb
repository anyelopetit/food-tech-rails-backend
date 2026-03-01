class CreateRecipes < ActiveRecord::Migration[7.1]
  def change
    create_table :recipes, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.text :description
      t.text :instructions
      t.integer :preparation_time
      t.integer :servings
      t.decimal :cost, precision: 10, scale: 2, default: 0
      t.integer :station
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :recipes, [:name, :tenant_id], unique: true
  end
end
