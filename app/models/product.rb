class Product < ApplicationRecord
  belongs_to :category
  belongs_to :tenant
  has_many :product_variations, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error
  has_many :product_recipes, dependent: :destroy
  has_many :recipes, through: :product_recipes
  has_many :product_raw_materials, dependent: :destroy
  has_many :raw_materials, through: :product_raw_materials

  enum station: {
    grill: 0,
    fryer: 1,
    oven: 2,
    cold: 3,
    drinks: 4
  }, _prefix: true

  validates :name, presence: true, uniqueness: { scope: :tenant_id }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :cost, numericality: { greater_than_or_equal_to: 0 }

  scope :visible, -> { where(is_visible: true) }
  scope :available, -> { where(is_available: true) }
end
