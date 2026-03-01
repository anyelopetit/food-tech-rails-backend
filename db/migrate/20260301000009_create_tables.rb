class CreateTables < ActiveRecord::Migration[7.1]
  def change
    create_table :tables, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.integer :floor, default: 1
      t.integer :seats, default: 4
      t.integer :shape, default: 0
      t.float :x, default: 0
      t.float :y, default: 0
      t.float :width, default: 100
      t.float :height, default: 100
      t.boolean :is_active, default: true
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :tables, [:name, :floor, :tenant_id], unique: true
  end
end
