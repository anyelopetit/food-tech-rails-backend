class CreateDigitalMenuConfigs < ActiveRecord::Migration[7.1]
  def change
    create_table :digital_menu_configs, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.string :primary_color, default: '#FF6B35'
      t.string :secondary_color, default: '#F7931E'
      t.text :logo_url
      t.text :banner_url
      t.jsonb :social_links, default: {}
      t.boolean :is_active, default: true

      t.timestamps
    end
  end
end
