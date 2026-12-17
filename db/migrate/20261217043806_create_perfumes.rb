class CreatePerfumes < ActiveRecord::Migration[8.1]
  def change
    create_table :perfumes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :folder, foreign_key: { on_delete: :nullify }
      t.string :name, null: false
      t.date :formulated_on
      t.text :description
      t.text :notes
      t.text :result

      t.timestamps
    end
  end
end
