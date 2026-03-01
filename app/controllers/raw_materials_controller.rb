class RawMaterialsController < ApplicationController
  before_action :authenticate_user!

  def create
    if RawMaterial.exists?(name: params[:name], tenant_id: current_tenant_id, is_active: true)
      render json: { message: "Ya existe una materia prima con el nombre '#{params[:name]}'" }, status: :conflict
      return
    end
    rm = RawMaterial.create!(raw_material_params.merge(tenant_id: current_tenant_id))
    render json: rm, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def index
    rms = RawMaterial.where(tenant_id: current_tenant_id, is_active: true)
    rms = rms.where("name ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 10).to_i
    sort_by = params[:sortBy] || 'name'
    sort_order = params[:sortOrder] || 'asc'
    total = rms.count
    data = rms.order(sort_by => sort_order).offset((page - 1) * limit).limit(limit)

    render json: { data: data, pagination: { page: page, limit: limit, total: total, pages: (total.to_f / limit).ceil } }
  end

  def show
    rm = RawMaterial.find_by(id: params[:id], tenant_id: current_tenant_id, is_active: true)
    rm ? (render json: rm) : (render json: { message: "Raw material not found" }, status: :not_found)
  end

  def update
    rm = RawMaterial.find_by(id: params[:id], tenant_id: current_tenant_id, is_active: true)
    unless rm
      render json: { message: "Raw material not found" }, status: :not_found
      return
    end
    if params[:name].present? && params[:name] != rm.name && RawMaterial.exists?(name: params[:name], tenant_id: current_tenant_id, is_active: true)
      render json: { message: "Ya existe una materia prima con el nombre '#{params[:name]}'" }, status: :conflict
      return
    end
    rm.update!(raw_material_params)
    render json: rm
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def destroy
    rm = RawMaterial.find_by(id: params[:id], tenant_id: current_tenant_id, is_active: true)
    unless rm
      render json: { message: "Raw material not found" }, status: :not_found
      return
    end
    rm.update!(is_active: false)
    render json: { message: 'Raw material deleted successfully' }
  end

  private

  def raw_material_params
    params.permit(:name, :unit, :stock, :minStock, :unitPrice).transform_keys { |k| k.underscore }
  end
end
