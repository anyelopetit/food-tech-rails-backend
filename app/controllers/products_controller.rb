class ProductsController < ApplicationController
  before_action :authenticate_user!

  # POST /products
  def create
    product = Product.new(product_params.merge(tenant_id: current_tenant_id))

    ActiveRecord::Base.transaction do
      product.save!

      # Create variations if provided
      if params[:variations].present?
        params[:variations].each do |v|
          product.product_variations.create!(name: v[:name], price_modifier: v[:priceModifier], cost_modifier: v[:costModifier], is_default: v[:isDefault])
        end
      end

      # Create product recipes if provided
      if params[:recipes].present?
        params[:recipes].each do |r|
          product.product_recipes.create!(recipe_id: r[:recipeId], quantity: r[:quantity] || 1, notes: r[:notes])
        end
      end
    end

    render json: product.as_json(include: { category: {}, product_variations: {}, product_recipes: { include: :recipe } }), status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  # GET /products
  def index
    products = Product.where(tenant_id: current_tenant_id)
                      .includes(:category, :product_variations)
                      .order(created_at: :desc)

    products = products.where("name ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    products = products.where(category_id: params[:categoryId]) if params[:categoryId].present?

    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 20).to_i
    total = products.count
    data = products.offset((page - 1) * limit).limit(limit)

    render json: {
      data: data.as_json(include: { category: { only: [:id, :name] }, product_variations: {} }),
      meta: { current_page: page, per_page: limit, last_page: (total.to_f / limit).ceil, total: total }
    }
  end

  # GET /products/visible
  def visible
    products = Product.where(tenant_id: current_tenant_id, is_visible: true, is_available: true)
                      .includes(:category)
                      .order(:name)

    render json: products.as_json(include: { category: { only: [:id, :name] } })
  end

  # GET /products/:id
  def show
    product = Product.where(tenant_id: current_tenant_id)
                     .includes(:category, :product_variations, product_recipes: :recipe)
                     .find_by(id: params[:id])

    if product
      render json: product.as_json(include: { category: {}, product_variations: {}, product_recipes: { include: :recipe } })
    else
      render json: { message: 'Product not found' }, status: :not_found
    end
  end

  # PUT /products/:id
  def update
    product = Product.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless product
      render json: { message: 'Product not found' }, status: :not_found
      return
    end

    ActiveRecord::Base.transaction do
      product.update!(product_params)

      if params[:variations].present?
        product.product_variations.destroy_all
        params[:variations].each do |v|
          product.product_variations.create!(name: v[:name], price_modifier: v[:priceModifier], cost_modifier: v[:costModifier], is_default: v[:isDefault])
        end
      end

      if params[:recipes].present?
        product.product_recipes.destroy_all
        params[:recipes].each do |r|
          product.product_recipes.create!(recipe_id: r[:recipeId], quantity: r[:quantity] || 1, notes: r[:notes])
        end
      end
    end

    render json: product.reload.as_json(include: { category: {}, product_variations: {}, product_recipes: { include: :recipe } })
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  # DELETE /products/:id
  def destroy
    product = Product.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless product
      render json: { message: 'Product not found' }, status: :not_found
      return
    end

    product.destroy
    render json: { message: 'Product deleted successfully' }
  end

  private

  def product_params
    params.permit(:name, :description, :price, :cost, :image, :stock, :isVisible, :isAvailable,
                  :instructions, :preparationTime, :servings, :minStock, :maxStock, :station, :categoryId,
                  tags: [])
          .transform_keys { |k| k.underscore }
  end
end
