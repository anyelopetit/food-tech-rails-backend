class User < ApplicationRecord
  has_secure_password

  belongs_to :tenant
  has_many :notifications, dependent: :nullify
  has_many :notification_settings, dependent: :destroy
  has_many :audit_logs, dependent: :nullify

  enum role: {
    staff: 0,
    admin: 1,
    waiter: 2,
    chef: 3,
    seller: 4,
    delivery: 5,
    cashier: 6,
    kitchen: 7,
    superadmin: 8
  }

  validates :email, presence: true, uniqueness: { scope: :tenant_id }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
end
