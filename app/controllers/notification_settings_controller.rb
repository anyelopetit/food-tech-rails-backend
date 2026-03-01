class NotificationSettingsController < ApplicationController
  before_action :authenticate_user!

  def show
    settings = NotificationSetting.find_or_create_by(tenant_id: current_tenant_id, user_id: current_user.id)
    render json: settings
  end

  def update
    settings = NotificationSetting.find_or_create_by(tenant_id: current_tenant_id, user_id: current_user.id)
    settings.update!(setting_params)
    render json: settings
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  private

  def setting_params
    params.permit(
      :order_created, :order_ready, :order_picked_up, :order_delivered, :order_delayed, :order_cancelled,
      :inventory_low_stock, :inventory_out_of_stock, :inventory_restocked,
      :discount_expiring, :new_customer, :daily_report, :weekly_report,
      :sound_enabled, :push_enabled, :email_enabled
    )
  end
end
