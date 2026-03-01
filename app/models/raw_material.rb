class RawMaterial < ApplicationRecord
  belongs_to :tenant
  has_many :recipe_raw_materials, dependent: :destroy
  has_many :recipes, through: :recipe_raw_materials
  has_many :product_raw_materials, dependent: :destroy
  has_many :products, through: :product_raw_materials

  validates :name, presence: true, uniqueness: { scope: :tenant_id }

  scope :active, -> { where(is_active: true) }
end
