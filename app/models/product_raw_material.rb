class ProductRawMaterial < ApplicationRecord
  belongs_to :product
  belongs_to :raw_material

  validates :quantity, numericality: { greater_than: 0 }
  validates :product_id, uniqueness: { scope: :raw_material_id }
end
