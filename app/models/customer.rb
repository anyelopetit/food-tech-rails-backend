class Customer < ApplicationRecord
  belongs_to :tenant
  has_many :orders, dependent: :nullify

  validates :phone, uniqueness: { scope: :tenant_id }, allow_blank: true
  validates :document, uniqueness: { scope: :tenant_id }, allow_blank: true

  def self.normalize_phone(phone)
    return nil if phone.blank?
    phone.strip.gsub(/^\+/, '').gsub(/\s/, '')
  end
end
