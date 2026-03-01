class CreateAdditionals < ActiveRecord::Migration[7.1]
  def change
    create_table :additionals, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.decimal :price, precision: 10, scale: 2, default: 0
      t.boolean :is_available, default: true
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :additionals, [:name, :tenant_id], unique: true
  end
end
