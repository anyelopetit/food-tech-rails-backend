class CategoriesController < ApplicationController
  before_action :authenticate_user!

  # POST /categories
  def create
    if Category.exists?(name: params[:name], tenant_id: current_tenant_id)
      render json: { message: 'Category with this name already exists' }, status: :conflict
      return
    end

    category = Category.new(category_params.merge(tenant_id: current_tenant_id))
    if category.save
      render json: category, status: :created
    else
      render json: { message: category.errors.full_messages.join(', ') }, status: :bad_request
    end
  end

  # GET /categories
  def index
    categories = Category.where(tenant_id: current_tenant_id)
                         .includes(:products)
                         .order(:order)
    render json: categories.as_json(methods: [], include: { products: { only: [:id, :name] } })
  end

  # GET /categories/visible
  def visible
    categories = Category.where(tenant_id: current_tenant_id, is_visible: true)
                         .order(:order)
    render json: categories
  end

  # GET /categories/:id
  def show
    category = Category.where(tenant_id: current_tenant_id)
                       .includes(:products)
                       .find_by(id: params[:id])
    if category
      render json: category.as_json(include: { products: {} })
    else
      render json: { message: 'Category not found' }, status: :not_found
    end
  end

  # PUT /categories/:id
  def update
    category = Category.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless category
      render json: { message: 'Category not found' }, status: :not_found
      return
    end

    if params[:name].present? && params[:name] != category.name
      if Category.exists?(name: params[:name], tenant_id: current_tenant_id)
        render json: { message: 'Category with this name already exists' }, status: :conflict
        return
      end
    end

    if category.update(category_params)
      render json: category
    else
      render json: { message: category.errors.full_messages.join(', ') }, status: :bad_request
    end
  end

  # DELETE /categories/:id
  def destroy
    category = Category.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless category
      render json: { message: 'Category not found' }, status: :not_found
      return
    end

    if category.products.exists?
      render json: { message: 'Cannot delete category with products' }, status: :bad_request
      return
    end

    category.destroy
    render json: { message: 'Category deleted successfully' }
  end

  private

  def category_params
    params.permit(:name, :description, :image, :order, :isVisible, :station)
          .transform_keys { |k| k.underscore }
  end
end
