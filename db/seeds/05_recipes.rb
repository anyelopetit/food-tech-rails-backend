puts "🍳 Processing Recipes..."

SeedHelper.config['tenants'].each do |tenant_config|
  tenant_data = SeedHelper.read_json(tenant_config['files']['tenant'])
  tenant = Tenant.find_by(subdomain: tenant_data['subdomain'])
  next unless tenant

  recipes_data = SeedHelper.read_json(tenant_config['files']['recipes'])
  next unless recipes_data

  # To link recipe raw materials properly we load all RMs in order of JSON array
  rm_data_original = SeedHelper.read_json(tenant_config['files']['rawMaterials'])
  raw_materials_list = rm_data_original.map { |rm| RawMaterial.find_by(name: rm['name'], tenant_id: tenant.id) }

  recipes_data.each do |data|
    recipe = Recipe.find_or_initialize_by(name: data['name'], tenant_id: tenant.id)
    recipe.description = data['description']
    recipe.instructions = data['instructions']
    recipe.preparation_time = data['preparationTime']
    recipe.servings = data['servings']
    recipe.cost = data['cost'] || 0.0
    recipe.station = data['station'] ? data['station'].downcase : 'grill'
    recipe.save!

    if data['rawMaterials']
      data['rawMaterials'].each do |rm_link|
        rm_index = rm_link['rawMaterialIndex']
        raw_material = raw_materials_list[rm_index]
        if raw_material
          rrm = RecipeRawMaterial.find_or_initialize_by(
            recipe_id: recipe.id,
            raw_material_id: raw_material.id
          )
          rrm.quantity = rm_link['quantity'] || 1.0
          rrm.save!
        end
      end
    end
  end
  puts "   ✅ Created/updated #{recipes_data.size} recipes for #{tenant.name}"
end
