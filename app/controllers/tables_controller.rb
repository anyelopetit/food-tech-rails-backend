class TablesController < ApplicationController
  before_action :authenticate_user!

  def create
    table = RestaurantTable.create!(table_params.merge(tenant_id: current_tenant_id))
    render json: table, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def index
    tables = RestaurantTable.where(tenant_id: current_tenant_id)
    tables = tables.where(floor: params[:floor].to_i) if params[:floor].present?

    render json: tables.order(:name).as_json(include: {
      orders: {
        conditions: { status: [:new_order, :confirmed, :preparing, :ready] },
        include: { customer: {}, order_items: { include: :product } }
      }
    })
  end

  def show
    table = RestaurantTable.find_by(id: params[:id], tenant_id: current_tenant_id)
    if table
      orders = table.orders.where(status: [:new_order, :confirmed, :preparing, :ready])
                    .includes(:customer, order_items: :product).order(created_at: :desc)
      render json: table.as_json.merge(orders: orders.as_json(include: { customer: {}, order_items: { include: :product } }))
    else
      render json: { message: 'Table not found' }, status: :not_found
    end
  end

  def update
    table = RestaurantTable.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless table
      render json: { message: 'Table not found' }, status: :not_found
      return
    end
    table.update!(table_params)
    render json: table
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def update_position
    table = RestaurantTable.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless table
      render json: { message: 'Table not found' }, status: :not_found
      return
    end
    table.update!(params.permit(:x, :y, :width, :height))
    render json: table
  end

  def destroy
    table = RestaurantTable.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless table
      render json: { message: 'Table not found' }, status: :not_found
      return
    end
    table.destroy
    render json: { message: 'Table deleted' }
  end

  private

  def table_params
    params.permit(:name, :floor, :seats, :shape, :x, :y, :width, :height, :isActive).transform_keys { |k| k.underscore }
  end
end
