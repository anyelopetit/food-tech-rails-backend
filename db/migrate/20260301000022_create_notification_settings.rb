class CreateNotificationSettings < ActiveRecord::Migration[7.1]
  def change
    create_table :notification_settings, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, type: :uuid, foreign_key: { on_delete: :cascade }

      # Order notifications
      t.boolean :order_created, default: true
      t.boolean :order_ready, default: true
      t.boolean :order_picked_up, default: true
      t.boolean :order_delivered, default: true
      t.boolean :order_delayed, default: true
      t.boolean :order_cancelled, default: true

      # Inventory notifications
      t.boolean :inventory_low_stock, default: true
      t.boolean :inventory_out_of_stock, default: true
      t.boolean :inventory_restocked, default: true

      # Other notifications
      t.boolean :discount_expiring, default: true
      t.boolean :new_customer, default: true
      t.boolean :daily_report, default: false
      t.boolean :weekly_report, default: false
      t.boolean :sound_enabled, default: true
      t.boolean :push_enabled, default: false
      t.boolean :email_enabled, default: false

      t.timestamps
    end

    add_index :notification_settings, [:tenant_id, :user_id], unique: true
  end
end
