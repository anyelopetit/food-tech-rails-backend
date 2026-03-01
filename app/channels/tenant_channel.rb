class TenantChannel < ApplicationCable::Channel
  def subscribed
    tenant_id = params[:tenant_id]
    return reject unless tenant_id

    stream_from "tenant_#{tenant_id}"
  end

  def join_kitchen(data)
    stream_from "kitchen_#{data['tenant_id']}"
  end

  def join_delivery(data)
    stream_from "delivery_#{data['tenant_id']}"
  end

  def join_pos(data)
    stream_from "pos_#{data['tenant_id']}"
  end

  def join_user(data)
    stream_from "user_#{data['user_id']}"
  end

  def unsubscribed
    stop_all_streams
  end
end
