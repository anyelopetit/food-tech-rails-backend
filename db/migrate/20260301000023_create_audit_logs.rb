class CreateAuditLogs < ActiveRecord::Migration[7.1]
  def change
    create_table :audit_logs, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, type: :uuid, foreign_key: { on_delete: :nullify }
      t.integer :action, null: false
      t.integer :audit_module, null: false
      t.string :entity_type
      t.string :entity_id
      t.text :description
      t.jsonb :metadata
      t.string :ip_address
      t.string :user_agent

      t.timestamps
    end

    add_index :audit_logs, [:tenant_id, :created_at]
  end
end
