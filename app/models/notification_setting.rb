class NotificationSetting < ApplicationRecord
  self.table_name = 'notification_settings'

  belongs_to :tenant
  belongs_to :user, optional: true

  validates :tenant_id, uniqueness: { scope: :user_id }
end
