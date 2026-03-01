class Discount < ApplicationRecord
  belongs_to :tenant
  has_many :orders, dependent: :nullify

  enum discount_type: { fixed: 0, percentage: 1 }

  validates :name, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :code, uniqueness: true, allow_blank: true
end
