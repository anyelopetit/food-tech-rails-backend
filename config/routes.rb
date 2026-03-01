Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  # Health check
  get 'health', to: proc { [200, {}, ['OK']] }

  # Auth
  post 'auth/login', to: 'auth#login'
  post 'auth/register', to: 'auth#register'
  post 'auth/superadmin/login', to: 'auth#superadmin_login'
  get  'auth/profile', to: 'auth#profile'

  # Tenants
  post   'tenants', to: 'tenants#create'
  post   'tenants/refresh-cors', to: 'tenants#refresh_cors'
  get    'tenants', to: 'tenants#index'
  get    'tenants/id/:id', to: 'tenants#find_by_id'
  get    'tenants/:subdomain', to: 'tenants#find_by_subdomain'
  put    'tenants/:id', to: 'tenants#update'
  delete 'tenants/:id', to: 'tenants#destroy'

  # Products
  post   'products', to: 'products#create'
  get    'products', to: 'products#index'
  get    'products/visible', to: 'products#visible'
  get    'products/:id', to: 'products#show'
  put    'products/:id', to: 'products#update'
  delete 'products/:id', to: 'products#destroy'

  # Categories
  post   'categories', to: 'categories#create'
  get    'categories', to: 'categories#index'
  get    'categories/visible', to: 'categories#visible'
  get    'categories/:id', to: 'categories#show'
  put    'categories/:id', to: 'categories#update'
  delete 'categories/:id', to: 'categories#destroy'

  # Orders
  post   'orders', to: 'orders#create'
  get    'orders', to: 'orders#index'
  get    'orders/stats', to: 'orders#stats'
  get    'orders/:id', to: 'orders#show'
  patch  'orders/:id', to: 'orders#update'
  patch  'orders/:id/status', to: 'orders#update_status'
  put    'orders/:id/status', to: 'orders#update_status'
  delete 'orders/:id', to: 'orders#destroy'

  # Customers
  post   'customers', to: 'customers#create'
  get    'customers', to: 'customers#index'
  get    'customers/stats', to: 'customers#stats'
  get    'customers/document/:document', to: 'customers#find_by_document'
  get    'customers/phone/:phone', to: 'customers#find_by_phone'
  get    'customers/:id', to: 'customers#show'
  patch  'customers/:id', to: 'customers#update'
  delete 'customers/:id', to: 'customers#destroy'

  # Payments
  post   'payments', to: 'payments#create'
  get    'payments', to: 'payments#index'
  get    'payments/stats', to: 'payments#stats'
  get    'payments/order/:order_id', to: 'payments#find_by_order'
  get    'payments/:id', to: 'payments#show'
  patch  'payments/:id', to: 'payments#update'
  post   'payments/:id/refund', to: 'payments#refund'
  delete 'payments/:id', to: 'payments#destroy'

  # Raw Materials
  resources :raw_materials, path: 'raw-materials', only: [:create, :index, :show, :update, :destroy]

  # Recipes
  resources :recipes, only: [:create, :index, :show, :update, :destroy] do
    member do
      post :recalculate_cost
    end
  end

  # Notifications
  get    'notifications', to: 'notifications#index'
  get    'notifications/unread-count', to: 'notifications#unread_count'
  patch  'notifications/:id/read', to: 'notifications#mark_as_read'
  post   'notifications/mark-all-read', to: 'notifications#mark_all_as_read'
  delete 'notifications/old', to: 'notifications#delete_old'
  delete 'notifications/:id', to: 'notifications#destroy'

  # Notification Settings
  get 'notification-settings', to: 'notification_settings#show'
  put 'notification-settings', to: 'notification_settings#update'

  # Audit Logs
  get    'audit', to: 'audit_logs#index'
  get    'audit/statistics', to: 'audit_logs#statistics'
  get    'audit/export', to: 'audit_logs#export_csv'
  delete 'audit/:id', to: 'audit_logs#destroy'

  # Analytics
  get 'analytics/dashboard-stats', to: 'analytics#dashboard_stats'
  get 'analytics/sales-by-category', to: 'analytics#sales_by_category'
  get 'analytics/orders-by-hour', to: 'analytics#orders_by_hour'
  get 'analytics/orders-by-weekday', to: 'analytics#orders_by_weekday'
  get 'analytics/order-types', to: 'analytics#order_types'
  get 'analytics/product-margins', to: 'analytics#product_margins'
  get 'analytics/kitchen-performance', to: 'analytics#kitchen_performance'
  get 'analytics/product-abc-analysis', to: 'analytics#product_abc_analysis'
  get 'analytics/profitability', to: 'analytics#profitability'
  get 'analytics/operational-kpis', to: 'analytics#operational_kpis'
  get 'analytics/sales-trends', to: 'analytics#sales_trends'
  get 'analytics/customer-insights', to: 'analytics#customer_insights'
  get 'analytics/cross-sell-opportunities', to: 'analytics#cross_sell_opportunities'

  # Digital Menu (public)
  get  'menu/config', to: 'digital_menu#config'
  get  'menu/categories', to: 'digital_menu#categories'
  get  'menu/products', to: 'digital_menu#products'
  get  'menu/promotions', to: 'digital_menu#promotions'
  get  'menu/combos', to: 'digital_menu#combos'
  post 'menu/orders', to: 'digital_menu#create_order'

  # Tables
  post   'tables', to: 'tables#create'
  get    'tables', to: 'tables#index'
  get    'tables/:id', to: 'tables#show'
  patch  'tables/:id', to: 'tables#update'
  patch  'tables/:id/position', to: 'tables#update_position'
  delete 'tables/:id', to: 'tables#destroy'

  # SuperAdmin
  get    'superadmin/dashboard-stats', to: 'superadmin#dashboard_stats'
  get    'superadmin/system-stats', to: 'superadmin#system_stats'
  get    'superadmin/tenants', to: 'superadmin#tenants'
  get    'superadmin/tenants/:id', to: 'superadmin#tenant_details'
  put    'superadmin/tenants/:id/status', to: 'superadmin#update_tenant_status'
  delete 'superadmin/tenants/:id', to: 'superadmin#delete_tenant'
  post   'superadmin/impersonate/:tenant_id', to: 'superadmin#impersonate'

  # Upload
  post   'upload/image', to: 'uploads#upload_image'
  post   'upload/images', to: 'uploads#upload_images'
  post   'upload/banner', to: 'uploads#upload_banner'
  delete 'upload/image', to: 'uploads#delete_image'

  # ActionCable
  mount ActionCable.server => '/cable'
end
