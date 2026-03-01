class RecipesController < ApplicationController
  before_action :authenticate_user!

  def create
    recipe = Recipe.new(recipe_params.merge(tenant_id: current_tenant_id))
    ActiveRecord::Base.transaction do
      recipe.save!
      if params[:rawMaterials].present?
        params[:rawMaterials].each do |rm|
          recipe.recipe_raw_materials.create!(raw_material_id: rm[:id], quantity: rm[:quantity], notes: rm[:notes])
        end
      end
      recipe.recalculate_cost!
    end
    render json: recipe.as_json(include: { recipe_raw_materials: { include: :raw_material } }), status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def index
    recipes = Recipe.where(tenant_id: current_tenant_id).includes(recipe_raw_materials: :raw_material)
    recipes = recipes.where("name ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 10).to_i
    total = recipes.count
    data = recipes.order(:name).offset((page - 1) * limit).limit(limit)
    render json: { data: data.as_json(include: { recipe_raw_materials: { include: :raw_material } }), pagination: { page: page, limit: limit, total: total, pages: (total.to_f / limit).ceil } }
  end

  def show
    recipe = Recipe.where(tenant_id: current_tenant_id).includes(recipe_raw_materials: :raw_material).find_by(id: params[:id])
    recipe ? (render json: recipe.as_json(include: { recipe_raw_materials: { include: :raw_material } })) : (render json: { message: 'Recipe not found' }, status: :not_found)
  end

  def update
    recipe = Recipe.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless recipe
      render json: { message: 'Recipe not found' }, status: :not_found
      return
    end
    ActiveRecord::Base.transaction do
      recipe.update!(recipe_params)
      if params[:rawMaterials].present?
        recipe.recipe_raw_materials.destroy_all
        params[:rawMaterials].each do |rm|
          recipe.recipe_raw_materials.create!(raw_material_id: rm[:id], quantity: rm[:quantity], notes: rm[:notes])
        end
      end
      recipe.recalculate_cost!
    end
    render json: recipe.reload.as_json(include: { recipe_raw_materials: { include: :raw_material } })
  rescue ActiveRecord::RecordInvalid => e
    render json: { message: e.message }, status: :bad_request
  end

  def destroy
    recipe = Recipe.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless recipe
      render json: { message: 'Recipe not found' }, status: :not_found
      return
    end
    recipe.destroy
    render json: { message: 'Recipe deleted successfully' }
  end

  def recalculate_cost
    recipe = Recipe.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless recipe
      render json: { message: 'Recipe not found' }, status: :not_found
      return
    end
    recipe.recalculate_cost!
    render json: recipe
  end

  private

  def recipe_params
    params.permit(:name, :description, :instructions, :preparationTime, :servings, :station).transform_keys { |k| k.underscore }
  end
end
