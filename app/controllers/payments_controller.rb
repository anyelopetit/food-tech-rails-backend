class PaymentsController < ApplicationController
  before_action :authenticate_user!

  def create
    order = Order.find_by(id: params[:orderId], tenant_id: current_tenant_id)
    unless order
      render json: { message: 'Order not found' }, status: :not_found
      return
    end

    existing = Payment.where(order_id: params[:orderId], status: [:pending, :paid])
    total_paid = existing.sum(:amount)
    remaining = order.total_price - total_paid

    if params[:amount].to_f > remaining
      render json: { message: "Payment amount exceeds remaining balance. Remaining: $#{remaining}" }, status: :bad_request
      return
    end

    transaction_id = params[:transactionId] || "TXN_#{Time.current.to_i}_#{SecureRandom.alphanumeric(6).upcase}"

    payment = Payment.create!(
      amount: params[:amount],
      method: params[:method]&.downcase,
      status: (params[:status] || 'pending').downcase,
      transaction_id: transaction_id,
      tenant_id: current_tenant_id,
      order_id: params[:orderId]
    )

    render json: payment.as_json(include: { order: { include: :customer } }), status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def index
    payments = Payment.where(tenant_id: current_tenant_id).includes(order: :customer)
    payments = payments.where(status: params[:status].downcase) if params[:status].present?
    payments = payments.where(method: params[:method].downcase) if params[:method].present?
    render json: payments.order(created_at: :desc).as_json(include: { order: { include: :customer } })
  end

  def stats
    today = Date.current.beginning_of_day
    payments = Payment.where(tenant_id: current_tenant_id)

    render json: {
      totalPayments: payments.count,
      todayPayments: payments.where("created_at >= ?", today).count,
      totalRevenue: payments.where(status: :paid).sum(:amount).to_f,
      todayRevenue: payments.where(status: :paid).where("created_at >= ?", today).sum(:amount).to_f,
      methodStats: payments.where(status: :paid).group(:method).sum(:amount)
    }
  end

  def find_by_order
    payments = Payment.where(order_id: params[:order_id], tenant_id: current_tenant_id).includes(order: :customer)
    render json: payments.order(created_at: :desc).as_json(include: { order: { include: :customer } })
  end

  def show
    payment = Payment.where(tenant_id: current_tenant_id).includes(order: [:customer, order_items: :product]).find_by(id: params[:id])
    payment ? (render json: payment.as_json(include: { order: { include: { customer: {}, order_items: { include: :product } } } })) : (render json: { message: 'Payment not found' }, status: :not_found)
  end

  def update
    payment = Payment.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless payment
      render json: { message: 'Payment not found' }, status: :not_found
      return
    end
    payment.update!(params.permit(:status, :method, :amount, :transactionId).transform_keys { |k| k.underscore })
    render json: payment.as_json(include: { order: { include: :customer } })
  end

  def refund
    payment = Payment.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless payment
      render json: { message: 'Payment not found' }, status: :not_found
      return
    end
    unless payment.status_paid?
      render json: { message: 'Payment is not in PAID status' }, status: :bad_request
      return
    end
    if params[:refundAmount].to_f > payment.amount
      render json: { message: 'Refund amount cannot exceed payment amount' }, status: :bad_request
      return
    end

    refund_payment = Payment.create!(
      amount: params[:refundAmount],
      method: payment.method,
      status: :refunded,
      transaction_id: "REFUND_#{payment.transaction_id}",
      tenant_id: current_tenant_id,
      order_id: payment.order_id
    )
    render json: refund_payment.as_json(include: { order: { include: :customer } }), status: :created
  end

  def destroy
    payment = Payment.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless payment
      render json: { message: 'Payment not found' }, status: :not_found
      return
    end
    payment.destroy
    render json: { message: 'Payment deleted successfully' }
  end
end
