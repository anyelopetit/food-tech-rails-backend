class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :method, null: false
      t.integer :status, default: 0, null: false
      t.string :transaction_id
      t.jsonb :split_details
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :order, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end
  end
end
