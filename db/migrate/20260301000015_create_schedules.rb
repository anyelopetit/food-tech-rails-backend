class CreateSchedules < ActiveRecord::Migration[7.1]
  def change
    create_table :schedules, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.integer :schedule_type, null: false
      t.integer :day_of_week, null: false
      t.string :open_time
      t.string :close_time
      t.boolean :is_active, default: true
      t.references :tenant, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end
  end
end
