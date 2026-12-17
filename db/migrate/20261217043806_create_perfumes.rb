class CreatePerfumes < ActiveRecord::Migration[8.1]
  def change
    create_table :perfumes do |t|
      t.string :name
      t.references :user, foreign_key: true

      t.timestamps
    end
  end
end
