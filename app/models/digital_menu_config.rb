class DigitalMenuConfig < ApplicationRecord
  belongs_to :tenant

  validates :tenant_id, uniqueness: true
end
