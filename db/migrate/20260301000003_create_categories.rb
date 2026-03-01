class CreateCategories < ActiveRecord::Migration[7.1]
  def change
    create_table :categories, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.text :description
      t.text :image
      t.integer :order, default: 0
      t.boolean :is_visible, default: true
      t.integer :station
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :categories, [:name, :tenant_id], unique: true
  end
end
