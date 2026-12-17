class CreateAccords < ActiveRecord::Migration[8.1]
  def change
    create_table :accords do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.date :formulated_on
      t.text :description
      t.text :notes
      t.text :result

      t.timestamps
    end
  end
end
