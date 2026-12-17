class CreateFormulas < ActiveRecord::Migration[8.1]
  def change
    create_table :formulas do |t|
      t.float :weight
      t.float :dilution
      t.references :perfume, foerign_key: true

      t.timestamps
    end
  end
end
