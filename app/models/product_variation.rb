class ProductVariation < ApplicationRecord
  belongs_to :product

  validates :name, presence: true, uniqueness: { scope: :product_id }
end
