class Order < ApplicationRecord
  belongs_to :tenant
  belongs_to :customer, optional: true
  belongs_to :restaurant_table, foreign_key: :table_id, optional: true
  belongs_to :delivery_user, class_name: 'User', optional: true
  belongs_to :discount, optional: true
  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :order_status_histories, dependent: :destroy

  enum status: {
    new_order: 0,
    confirmed: 1,
    preparing: 2,
    ready: 3,
    delivered: 4,
    cancelled: 5
  }

  enum order_type: {
    dine_in: 0,
    takeaway: 1,
    delivery: 2
  }, _prefix: true

  validates :order_number, presence: true, uniqueness: true

  scope :active, -> { where.not(status: :cancelled) }
end
