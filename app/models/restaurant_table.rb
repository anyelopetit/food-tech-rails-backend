class RestaurantTable < ApplicationRecord
  self.table_name = 'tables'

  belongs_to :tenant
  has_many :orders, foreign_key: :table_id, dependent: :nullify

  enum shape: { rectangular: 0, round: 1 }

  validates :name, presence: true, uniqueness: { scope: [:floor, :tenant_id] }
end
