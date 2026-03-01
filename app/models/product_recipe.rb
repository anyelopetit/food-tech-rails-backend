class ProductRecipe < ApplicationRecord
  belongs_to :product
  belongs_to :recipe

  validates :product_id, uniqueness: { scope: :recipe_id }
end
