class Additional < ApplicationRecord
  belongs_to :tenant
  has_many :order_item_additionals, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :tenant_id }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
end
