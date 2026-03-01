class Tenant < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :categories, dependent: :destroy
  has_many :products, dependent: :destroy
  has_many :additionals, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :discounts, dependent: :destroy
  has_many :delivery_zones, dependent: :destroy
  has_many :schedules, dependent: :destroy
  has_many :raw_materials, dependent: :destroy
  has_many :recipes, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :notification_settings, dependent: :destroy
  has_many :audit_logs, dependent: :destroy
  has_many :operational_costs, dependent: :destroy
  has_many :restaurant_tables, dependent: :destroy
  has_one :digital_menu_config, dependent: :destroy

  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true
  validates :schema, presence: true, uniqueness: true
end
