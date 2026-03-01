class Recipe < ApplicationRecord
  belongs_to :tenant
  has_many :recipe_raw_materials, dependent: :destroy
  has_many :raw_materials, through: :recipe_raw_materials
  has_many :product_recipes, dependent: :destroy
  has_many :products, through: :product_recipes

  enum station: {
    grill: 0,
    fryer: 1,
    oven: 2,
    cold: 3,
    drinks: 4
  }, _prefix: true

  validates :name, presence: true, uniqueness: { scope: :tenant_id }

  def calculate_cost
    recipe_raw_materials.includes(:raw_material).sum do |rrm|
      rrm.quantity * (rrm.raw_material&.unit_price || 0)
    end
  end

  def recalculate_cost!
    update!(cost: calculate_cost)
  end
end
