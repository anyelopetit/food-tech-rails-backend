class AuditLog < ApplicationRecord
  belongs_to :tenant
  belongs_to :user, optional: true

  enum action: {
    create_action: 0,
    update_action: 1,
    delete_action: 2,
    login: 3,
    logout: 4,
    view: 5,
    export: 6,
    import: 7,
    status_change: 8,
    bulk_update: 9,
    configuration: 10,
    permission_change: 11,
    system_event: 12
  }, _prefix: true

  enum audit_module: {
    auth_module: 0,
    users_module: 1,
    products_module: 2,
    orders_module: 3,
    customers_module: 4,
    payments_module: 5,
    categories_module: 6,
    tenants_module: 7,
    raw_materials_module: 8,
    recipes_module: 9,
    notifications_module: 10,
    tables_module: 11,
    analytics_module: 12,
    system_module: 13
  }, _prefix: true
end
