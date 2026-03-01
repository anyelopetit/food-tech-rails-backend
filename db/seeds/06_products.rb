puts "🍔 Processing Products..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  products_data = SeedHelper.read_json(tenant_config['files']['products'])
  next unless products_data

  categories_list = SeedHelper.read_json(tenant_config['files']['categories']).map { |c| Category.find_by(name: c['name'], tenant_id: tenant.id) }
  raw_materials_list = SeedHelper.read_json(tenant_config['files']['rawMaterials']).map { |rm| RawMaterial.find_by(name: rm['name'], tenant_id: tenant.id) }
  recipes_list = tenant_config['files']['recipes'] ? SeedHelper.read_json(tenant_config['files']['recipes']).map { |r| Recipe.find_by(name: r['name'], tenant_id: tenant.id) } : []

  products_data.each do |data|
    product = Product.find_or_initialize_by(name: data['name'], tenant_id: tenant.id)
    product.category_id = categories_list[data['categoryIndex']]&.id
    next unless product.category_id

    product.description = data['description']
    product.price = data['price'] || 0.0
    product.cost = data['cost'] || 0.0
    product.image = data['image']
    product.tags = data['tags'] || []
    product.stock = data['stock'] || 0
    product.is_visible = data['isVisible'].nil? ? true : data['isVisible']
    product.is_available = data['isAvailable'].nil? ? true : data['isAvailable']
    product.instructions = data['instructions']
    product.preparation_time = data['preparationTime']
    product.servings = data['servings']
    product.min_stock = data['minStock'] || 0
    product.max_stock = data['maxStock'] || 0
    product.station = data['station'] ? data['station'].downcase : 'grill'
    product.save!

    if data['variations']
      data['variations'].each do |v|
        pv = ProductVariation.find_or_initialize_by(name: v['name'], product_id: product.id)
        pv.price_modifier = v['priceModifier'] || 0.0
        pv.cost_modifier = v['costModifier'] || 0.0
        pv.is_default = v['isDefault'].nil? ? false : v['isDefault']
        pv.save!
      end
    end

    if data['rawMaterials']
      data['rawMaterials'].each do |rm_link|
        rm_index = rm_link['rawMaterialIndex']
        raw_material = raw_materials_list[rm_index]
        if raw_material
          prm = ProductRawMaterial.find_or_initialize_by(product_id: product.id, raw_material_id: raw_material.id)
          prm.quantity = rm_link['quantity'] || 1.0
          prm.save!
        end
      end
    end

    if data['recipeIndexes']
      data['recipeIndexes'].each do |recipe_index|
        recipe = recipes_list[recipe_index]
        if recipe
          pr = ProductRecipe.find_or_initialize_by(product_id: product.id, recipe_id: recipe.id)
          pr.quantity = 1.0
          pr.save!
        end
      end
    end
  end
  puts "   ✅ Created/updated #{products_data.size} products for #{tenant.name}"
end
