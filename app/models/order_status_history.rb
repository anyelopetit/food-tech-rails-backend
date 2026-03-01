class OrderStatusHistory < ApplicationRecord
  belongs_to :order

  enum status: {
    new_order: 0,
    confirmed: 1,
    preparing: 2,
    ready: 3,
    delivered: 4,
    cancelled: 5
  }
end
