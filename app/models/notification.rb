class Notification < ApplicationRecord
  belongs_to :tenant
  belongs_to :user, optional: true

  enum notification_type: {
    order_created: 0,
    order_confirmed: 1,
    order_ready: 2,
    order_picked_up: 3,
    order_delivered: 4,
    order_cancelled: 5,
    order_delayed: 6,
    inventory_low_stock: 7,
    inventory_out_of_stock: 8,
    inventory_restocked: 9,
    discount_expiring: 10,
    product_created: 11,
    new_customer: 12,
    system_alert: 13
  }

  enum priority: { low: 0, medium: 1, high: 2, urgent: 3 }, _prefix: true

  validates :title, presence: true

  scope :unread, -> { where(is_read: false) }
  scope :recent, -> { order(created_at: :desc) }
end
