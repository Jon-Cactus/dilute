# Creates the shared ingredient catalogue from db/seeds/ingredients.yml
# It can be run again after changing the file: it updates the ingredients that already exist
puts "Creating ingredients..."

catalogue = YAML.load_file("db/seeds/ingredients.yml")

catalogue.each do |_category, ingredients|
  ingredients.each do |data|
    ingredient = Ingredient.catalogue.find_or_initialize_by(name: data["name"])
    ingredient.default_dilution = data["dilution"]
    ingredient.ifra_limit = data["limit"]
    ingredient.ifra_group = data["group"]
    ingredient.ifra_note = data["note"]
    ingredient.save!
  end
end

puts "... #{Ingredient.catalogue.count} ingredients in the catalogue."
