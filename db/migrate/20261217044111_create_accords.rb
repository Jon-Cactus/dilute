class CreateAccords < ActiveRecord::Migration[8.1]
  def change
    create_table :accords do |t|
      t.string :name
      t.float :weight
      t.float :dilution
      t.references :formula, :user, foreign_key: true

      t.timestamps
    end
  end
end
