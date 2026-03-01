class NotificationsController < ApplicationController
  before_action :authenticate_user!

  def index
    notifications = Notification.where(tenant_id: current_tenant_id)
    notifications = notifications.where(user_id: [current_user.id, nil]) unless current_user.admin? || current_user.superadmin?
    notifications = notifications.where(notification_type: params[:type]) if params[:type].present?
    render json: notifications.recent.limit(params[:limit] || 50)
  end

  def unread_count
    count = Notification.where(tenant_id: current_tenant_id, is_read: false)
    count = count.where(user_id: [current_user.id, nil]) unless current_user.admin? || current_user.superadmin?
    render json: { count: count.count }
  end

  def mark_as_read
    notification = Notification.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless notification
      render json: { message: 'Notification not found' }, status: :not_found
      return
    end
    notification.update!(is_read: true, read_at: Time.current)
    render json: notification
  end

  def mark_all_as_read
    Notification.where(tenant_id: current_tenant_id, is_read: false).update_all(is_read: true, read_at: Time.current)
    render json: { message: 'All notifications marked as read' }
  end

  def destroy
    notification = Notification.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless notification
      render json: { message: 'Notification not found' }, status: :not_found
      return
    end
    notification.destroy
    render json: { message: 'Notification deleted' }
  end

  def delete_old
    days = (params[:days] || 30).to_i
    deleted = Notification.where(tenant_id: current_tenant_id).where("created_at < ?", days.days.ago).delete_all
    render json: { message: "#{deleted} old notifications deleted" }
  end
end
