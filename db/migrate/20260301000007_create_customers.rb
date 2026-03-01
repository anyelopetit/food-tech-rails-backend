class CreateCustomers < ActiveRecord::Migration[7.1]
  def change
    create_table :customers, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name
      t.string :email
      t.string :phone
      t.text :address
      t.text :notes
      t.datetime :last_order_date
      t.integer :total_orders, default: 0
      t.decimal :total_spent, precision: 10, scale: 2, default: 0
      t.string :document
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :customers, [:phone, :tenant_id], unique: true
    add_index :customers, [:document, :tenant_id], unique: true, where: "document IS NOT NULL"
  end
end
