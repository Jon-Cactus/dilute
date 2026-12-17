class CreateVersions < ActiveRecord::Migration[8.1]
  def up
    create_table :versions do |t|
      # A version belongs to a perfume or to an accord
      t.references :perfume, foreign_key: true
      t.references :accord, foreign_key: true
      t.string :name, null: false
      t.date :formulated_on
      t.text :description
      t.text :notes
      t.text :result

      t.timestamps
    end

    # Every perfume and accord created before versions existed gets a "V1" with its details
    execute "INSERT INTO versions (perfume_id, name, formulated_on, description, notes, result, created_at, updated_at)
             SELECT id, 'V1', formulated_on, description, notes, result, created_at, updated_at FROM perfumes"
    execute "INSERT INTO versions (accord_id, name, formulated_on, description, notes, result, created_at, updated_at)
             SELECT id, 'V1', formulated_on, description, notes, result, created_at, updated_at FROM accords"

    remove_columns :perfumes, :formulated_on, :description, :notes, :result
    remove_columns :accords, :formulated_on, :description, :notes, :result
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
