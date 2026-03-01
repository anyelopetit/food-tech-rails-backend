class CreateOperationalCosts < ActiveRecord::Migration[7.1]
  def change
    create_table :operational_costs, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.integer :category, null: false
      t.text :description
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.date :date
      t.integer :recurrence, default: 0

      t.timestamps
    end
  end
end
