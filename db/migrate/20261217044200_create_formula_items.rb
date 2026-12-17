# One row of a formula sheet. Perfumes and accords both own rows.
class CreateFormulaItems < ActiveRecord::Migration[8.1]
  def change
    create_table :formula_items do |t|
      t.references :formulable, polymorphic: true, null: false, index: false
      t.references :ingredient, foreign_key: true
      t.references :accord, foreign_key: true
      t.string :section, null: false
      t.integer :position, null: false, default: 0
      # % of material in the diluted ingredient. Null on an accord row means "use the accord's own dilution".
      t.decimal :dilution, precision: 7, scale: 4
      t.decimal :weight, precision: 10, scale: 4
      t.boolean :mixed, null: false, default: false
      t.string :comment

      t.timestamps
    end

    add_index :formula_items, %i[formulable_type formulable_id section position]
    add_check_constraint :formula_items, "ingredient_id IS NULL OR accord_id IS NULL",
                         name: "formula_items_ingredient_or_accord"
    add_check_constraint :formula_items, "dilution BETWEEN 0 AND 100", name: "formula_items_dilution_range"
    add_check_constraint :formula_items, "weight >= 0", name: "formula_items_weight_positive"
  end
end
