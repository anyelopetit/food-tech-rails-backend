class OrderItemAdditional < ApplicationRecord
  belongs_to :order_item
  belongs_to :additional

  validates :quantity, numericality: { greater_than: 0 }
end
