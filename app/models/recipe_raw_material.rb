class RecipeRawMaterial < ApplicationRecord
  belongs_to :recipe
  belongs_to :raw_material

  validates :quantity, numericality: { greater_than: 0 }
  validates :recipe_id, uniqueness: { scope: :raw_material_id }
end
