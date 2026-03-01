class Payment < ApplicationRecord
  belongs_to :tenant
  belongs_to :order

  enum method: { cash: 0, card: 1, mercado_pago: 2, transfer: 3, other: 4 }, _prefix: true
  enum status: { pending: 0, paid: 1, failed: 2, refunded: 3 }, _prefix: true

  validates :amount, numericality: { greater_than: 0 }
end
