class CreateIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients do |t|
      # No user: part of the shared catalogue. With a user: added by them, visible only to them.
      t.references :user, foreign_key: true
      t.string :name, null: false
      # Dilution (% material) to fill in when the ingredient is picked, e.g. 0 for a solvent.
      t.decimal :default_dilution, precision: 7, scale: 4
      # IFRA maximum in the finished product, category 4 (fine fragrance), in %.
      t.decimal :ifra_limit, precision: 7, scale: 4
      # Ingredients in the same group share one limit, e.g. the rose ketones.
      t.string :ifra_group
      t.string :ifra_note

      t.timestamps
    end

    add_index :ingredients, "user_id, lower(name)", unique: true, nulls_not_distinct: true,
                                                    name: "index_ingredients_on_user_and_lower_name"
  end
end
