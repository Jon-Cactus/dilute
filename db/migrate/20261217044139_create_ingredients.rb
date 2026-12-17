class CreateIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients do |t|
      t.string :name
      t.float :weight
      t.float :dilution
      t.references :accord, :formula, foreign_key: true

      t.timestamps
    end
  end
end
