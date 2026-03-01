class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product
  has_many :order_item_additionals, dependent: :destroy

  enum station: {
    grill: 0,
    fryer: 1,
    oven: 2,
    cold: 3,
    drinks: 4
  }, _prefix: true

  validates :quantity, numericality: { greater_than: 0 }
end
