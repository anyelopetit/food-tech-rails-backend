class CreateTenants < ActiveRecord::Migration[7.1]
  def change
    enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')

    create_table :tenants, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.string :subdomain, null: false
      t.string :schema, null: false
      t.string :address
      t.string :phone
      t.string :email
      t.text :logo
      t.text :description
      t.boolean :is_active, default: true

      t.timestamps
    end

    add_index :tenants, :subdomain, unique: true
    add_index :tenants, :schema, unique: true
  end
end
