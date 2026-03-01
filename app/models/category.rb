class Category < ApplicationRecord
  belongs_to :tenant
  has_many :products, dependent: :restrict_with_error

  enum station: {
    grill: 0,
    fryer: 1,
    oven: 2,
    cold: 3,
    drinks: 4
  }, _prefix: true

  validates :name, presence: true, uniqueness: { scope: :tenant_id }

  scope :visible, -> { where(is_visible: true) }
  scope :ordered, -> { order(:order) }
end
