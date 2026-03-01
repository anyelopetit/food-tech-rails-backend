# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_03_01_000026) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "additionals", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.decimal "price", precision: 10, scale: 2, default: "0.0"
    t.boolean "is_available", default: true
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "tenant_id"], name: "index_additionals_on_name_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_additionals_on_tenant_id"
  end

  create_table "audit_logs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "tenant_id", null: false
    t.uuid "user_id"
    t.integer "action", null: false
    t.integer "audit_module", null: false
    t.string "entity_type"
    t.string "entity_id"
    t.text "description"
    t.jsonb "metadata"
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "created_at"], name: "index_audit_logs_on_tenant_id_and_created_at"
    t.index ["tenant_id"], name: "index_audit_logs_on_tenant_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "categories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.text "image"
    t.integer "order", default: 0
    t.boolean "is_visible", default: true
    t.integer "station"
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "tenant_id"], name: "index_categories_on_name_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_categories_on_tenant_id"
  end

  create_table "customers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "phone"
    t.text "address"
    t.text "notes"
    t.datetime "last_order_date"
    t.integer "total_orders", default: 0
    t.decimal "total_spent", precision: 10, scale: 2, default: "0.0"
    t.string "document"
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["document", "tenant_id"], name: "index_customers_on_document_and_tenant_id", unique: true, where: "(document IS NOT NULL)"
    t.index ["phone", "tenant_id"], name: "index_customers_on_phone_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_customers_on_tenant_id"
  end

  create_table "delivery_zones", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.jsonb "polygon_coords"
    t.decimal "delivery_fee", precision: 10, scale: 2, default: "0.0"
    t.decimal "min_order_amount", precision: 10, scale: 2
    t.integer "estimated_time"
    t.boolean "is_active", default: true
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "tenant_id"], name: "index_delivery_zones_on_name_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_delivery_zones_on_tenant_id"
  end

  create_table "digital_menu_configs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "tenant_id", null: false
    t.string "primary_color", default: "#FF6B35"
    t.string "secondary_color", default: "#F7931E"
    t.text "logo_url"
    t.text "banner_url"
    t.jsonb "social_links", default: {}
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id"], name: "index_digital_menu_configs_on_tenant_id", unique: true
  end

  create_table "discounts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "code"
    t.integer "discount_type", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.decimal "min_order_amount", precision: 10, scale: 2
    t.decimal "max_discount_amount", precision: 10, scale: 2
    t.datetime "start_date"
    t.datetime "end_date"
    t.integer "usage_limit"
    t.integer "usage_count", default: 0
    t.boolean "is_active", default: true
    t.text "applicable_days", default: [], array: true
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_discounts_on_code", unique: true, where: "(code IS NOT NULL)"
    t.index ["tenant_id"], name: "index_discounts_on_tenant_id"
  end

  create_table "notification_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "tenant_id", null: false
    t.uuid "user_id"
    t.boolean "order_created", default: true
    t.boolean "order_ready", default: true
    t.boolean "order_picked_up", default: true
    t.boolean "order_delivered", default: true
    t.boolean "order_delayed", default: true
    t.boolean "order_cancelled", default: true
    t.boolean "inventory_low_stock", default: true
    t.boolean "inventory_out_of_stock", default: true
    t.boolean "inventory_restocked", default: true
    t.boolean "discount_expiring", default: true
    t.boolean "new_customer", default: true
    t.boolean "daily_report", default: false
    t.boolean "weekly_report", default: false
    t.boolean "sound_enabled", default: true
    t.boolean "push_enabled", default: false
    t.boolean "email_enabled", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "user_id"], name: "index_notification_settings_on_tenant_id_and_user_id", unique: true
    t.index ["tenant_id"], name: "index_notification_settings_on_tenant_id"
    t.index ["user_id"], name: "index_notification_settings_on_user_id"
  end

  create_table "notifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "notification_type", null: false
    t.string "title", null: false
    t.text "message"
    t.boolean "is_read", default: false
    t.integer "priority", default: 0
    t.jsonb "metadata"
    t.datetime "read_at"
    t.string "related_id"
    t.string "related_type"
    t.uuid "tenant_id", null: false
    t.uuid "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "is_read"], name: "index_notifications_on_tenant_id_and_is_read"
    t.index ["tenant_id"], name: "index_notifications_on_tenant_id"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "operational_costs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "tenant_id", null: false
    t.integer "category", null: false
    t.text "description"
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.date "date"
    t.integer "recurrence", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id"], name: "index_operational_costs_on_tenant_id"
  end

  create_table "order_item_additionals", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "quantity", default: 1
    t.decimal "unit_price", precision: 10, scale: 2, null: false
    t.decimal "total_price", precision: 10, scale: 2, null: false
    t.uuid "order_item_id", null: false
    t.uuid "additional_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["additional_id"], name: "index_order_item_additionals_on_additional_id"
    t.index ["order_item_id"], name: "index_order_item_additionals_on_order_item_id"
  end

  create_table "order_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "quantity", default: 1, null: false
    t.decimal "unit_price", precision: 10, scale: 2, null: false
    t.decimal "total_price", precision: 10, scale: 2, null: false
    t.text "notes"
    t.integer "station"
    t.uuid "order_id", null: false
    t.uuid "product_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "order_status_histories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "order_id", null: false
    t.integer "status", null: false
    t.datetime "timestamp", default: -> { "CURRENT_TIMESTAMP" }
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_status_histories_on_order_id"
  end

  create_table "orders", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "order_number", null: false
    t.integer "status", default: 0, null: false
    t.decimal "total_price", precision: 10, scale: 2, default: "0.0"
    t.decimal "subtotal", precision: 10, scale: 2, default: "0.0"
    t.decimal "tax_amount", precision: 10, scale: 2, default: "0.0"
    t.decimal "discount_amount", precision: 10, scale: 2, default: "0.0"
    t.decimal "delivery_fee", precision: 10, scale: 2, default: "0.0"
    t.integer "order_type", default: 0, null: false
    t.text "delivery_address"
    t.text "notes"
    t.integer "estimated_time"
    t.datetime "preparation_started_at"
    t.datetime "preparation_completed_at"
    t.uuid "tenant_id", null: false
    t.uuid "customer_id"
    t.uuid "table_id"
    t.uuid "delivery_user_id"
    t.uuid "discount_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_orders_on_customer_id"
    t.index ["discount_id"], name: "index_orders_on_discount_id"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["table_id"], name: "index_orders_on_table_id"
    t.index ["tenant_id"], name: "index_orders_on_tenant_id"
  end

  create_table "payments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.integer "method", null: false
    t.integer "status", default: 0, null: false
    t.string "transaction_id"
    t.jsonb "split_details"
    t.uuid "tenant_id", null: false
    t.uuid "order_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_payments_on_order_id"
    t.index ["tenant_id"], name: "index_payments_on_tenant_id"
  end

  create_table "product_raw_materials", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.float "quantity", null: false
    t.uuid "product_id", null: false
    t.uuid "raw_material_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "raw_material_id"], name: "idx_product_raw_materials_unique", unique: true
    t.index ["product_id"], name: "index_product_raw_materials_on_product_id"
    t.index ["raw_material_id"], name: "index_product_raw_materials_on_raw_material_id"
  end

  create_table "product_recipes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.float "quantity", default: 1.0
    t.text "notes"
    t.uuid "product_id", null: false
    t.uuid "recipe_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "recipe_id"], name: "index_product_recipes_on_product_id_and_recipe_id", unique: true
    t.index ["product_id"], name: "index_product_recipes_on_product_id"
    t.index ["recipe_id"], name: "index_product_recipes_on_recipe_id"
  end

  create_table "product_variations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.decimal "price_modifier", precision: 10, scale: 2, default: "0.0"
    t.decimal "cost_modifier", precision: 10, scale: 2, default: "0.0"
    t.boolean "is_default", default: false
    t.uuid "product_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "product_id"], name: "index_product_variations_on_name_and_product_id", unique: true
    t.index ["product_id"], name: "index_product_variations_on_product_id"
  end

  create_table "products", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.decimal "price", precision: 10, scale: 2, default: "0.0"
    t.decimal "cost", precision: 10, scale: 2, default: "0.0"
    t.text "image"
    t.text "tags", default: [], array: true
    t.integer "stock", default: 0
    t.boolean "is_visible", default: true
    t.boolean "is_available", default: true
    t.text "instructions"
    t.integer "preparation_time"
    t.integer "servings"
    t.integer "min_stock", default: 0
    t.integer "max_stock", default: 0
    t.integer "station"
    t.uuid "category_id", null: false
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["name", "tenant_id"], name: "index_products_on_name_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_products_on_tenant_id"
  end

  create_table "raw_materials", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "unit"
    t.float "stock", default: 0.0
    t.float "min_stock", default: 0.0
    t.boolean "is_active", default: true
    t.decimal "unit_price", precision: 10, scale: 2, default: "0.0"
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "tenant_id"], name: "index_raw_materials_on_name_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_raw_materials_on_tenant_id"
  end

  create_table "recipe_raw_materials", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.float "quantity", null: false
    t.text "notes"
    t.uuid "recipe_id", null: false
    t.uuid "raw_material_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["raw_material_id"], name: "index_recipe_raw_materials_on_raw_material_id"
    t.index ["recipe_id", "raw_material_id"], name: "idx_recipe_raw_materials_unique", unique: true
    t.index ["recipe_id"], name: "index_recipe_raw_materials_on_recipe_id"
  end

  create_table "recipes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.text "instructions"
    t.integer "preparation_time"
    t.integer "servings"
    t.decimal "cost", precision: 10, scale: 2, default: "0.0"
    t.integer "station"
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "tenant_id"], name: "index_recipes_on_name_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_recipes_on_tenant_id"
  end

  create_table "schedules", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "schedule_type", null: false
    t.integer "day_of_week", null: false
    t.string "open_time"
    t.string "close_time"
    t.boolean "is_active", default: true
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id"], name: "index_schedules_on_tenant_id"
  end

  create_table "tables", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.integer "floor", default: 1
    t.integer "seats", default: 4
    t.integer "shape", default: 0
    t.float "x", default: 0.0
    t.float "y", default: 0.0
    t.float "width", default: 100.0
    t.float "height", default: 100.0
    t.boolean "is_active", default: true
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "floor", "tenant_id"], name: "index_tables_on_name_and_floor_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_tables_on_tenant_id"
  end

  create_table "tenants", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "subdomain", null: false
    t.string "schema", null: false
    t.string "address"
    t.string "phone"
    t.string "email"
    t.text "logo"
    t.text "description"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["schema"], name: "index_tenants_on_schema", unique: true
    t.index ["subdomain"], name: "index_tenants_on_subdomain", unique: true
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "first_name"
    t.string "last_name"
    t.integer "role", default: 0, null: false
    t.boolean "is_active", default: true
    t.datetime "last_login_at"
    t.uuid "tenant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email", "tenant_id"], name: "index_users_on_email_and_tenant_id", unique: true
    t.index ["tenant_id"], name: "index_users_on_tenant_id"
  end

  add_foreign_key "additionals", "tenants", on_delete: :cascade
  add_foreign_key "audit_logs", "tenants", on_delete: :cascade
  add_foreign_key "audit_logs", "users", on_delete: :nullify
  add_foreign_key "categories", "tenants", on_delete: :cascade
  add_foreign_key "customers", "tenants", on_delete: :cascade
  add_foreign_key "delivery_zones", "tenants", on_delete: :cascade
  add_foreign_key "digital_menu_configs", "tenants", on_delete: :cascade
  add_foreign_key "discounts", "tenants", on_delete: :cascade
  add_foreign_key "notification_settings", "tenants", on_delete: :cascade
  add_foreign_key "notification_settings", "users", on_delete: :cascade
  add_foreign_key "notifications", "tenants", on_delete: :cascade
  add_foreign_key "notifications", "users", on_delete: :nullify
  add_foreign_key "operational_costs", "tenants", on_delete: :cascade
  add_foreign_key "order_item_additionals", "additionals", on_delete: :cascade
  add_foreign_key "order_item_additionals", "order_items", on_delete: :cascade
  add_foreign_key "order_items", "orders", on_delete: :cascade
  add_foreign_key "order_items", "products", on_delete: :cascade
  add_foreign_key "order_status_histories", "orders", on_delete: :cascade
  add_foreign_key "orders", "customers", on_delete: :nullify
  add_foreign_key "orders", "discounts", on_delete: :nullify
  add_foreign_key "orders", "tables", on_delete: :nullify
  add_foreign_key "orders", "tenants", on_delete: :cascade
  add_foreign_key "orders", "users", column: "delivery_user_id"
  add_foreign_key "payments", "orders", on_delete: :cascade
  add_foreign_key "payments", "tenants", on_delete: :cascade
  add_foreign_key "product_raw_materials", "products", on_delete: :cascade
  add_foreign_key "product_raw_materials", "raw_materials", on_delete: :cascade
  add_foreign_key "product_recipes", "products", on_delete: :cascade
  add_foreign_key "product_recipes", "recipes", on_delete: :cascade
  add_foreign_key "product_variations", "products", on_delete: :cascade
  add_foreign_key "products", "categories", on_delete: :cascade
  add_foreign_key "products", "tenants", on_delete: :cascade
  add_foreign_key "raw_materials", "tenants", on_delete: :cascade
  add_foreign_key "recipe_raw_materials", "raw_materials", on_delete: :cascade
  add_foreign_key "recipe_raw_materials", "recipes", on_delete: :cascade
  add_foreign_key "recipes", "tenants", on_delete: :cascade
  add_foreign_key "schedules", "tenants", on_delete: :cascade
  add_foreign_key "tables", "tenants", on_delete: :cascade
  add_foreign_key "users", "tenants", on_delete: :cascade
end
