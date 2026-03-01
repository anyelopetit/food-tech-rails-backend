class CreateNotifications < ActiveRecord::Migration[7.1]
  def change
    create_table :notifications, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.integer :notification_type, null: false
      t.string :title, null: false
      t.text :message
      t.boolean :is_read, default: false
      t.integer :priority, default: 0
      t.jsonb :metadata
      t.datetime :read_at
      t.string :related_id
      t.string :related_type
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, type: :uuid, foreign_key: { on_delete: :nullify }

      t.timestamps
    end

    add_index :notifications, [:tenant_id, :is_read]
  end
end
