class MoveFormulaItemsToVersions < ActiveRecord::Migration[8.1]
  def up
    add_reference :formula_items, :version, foreign_key: true
    add_reference :formula_items, :accord_version, foreign_key: { to_table: :versions }

    # Each row moves to the V1 of its perfume or accord
    execute "UPDATE formula_items SET version_id = versions.id FROM versions
             WHERE formulable_type = 'Perfume' AND formulable_id = versions.perfume_id"
    execute "UPDATE formula_items SET version_id = versions.id FROM versions
             WHERE formulable_type = 'Accord' AND formulable_id = versions.accord_id"
    # A row with an accord now uses the V1 of that accord
    execute "UPDATE formula_items SET accord_version_id = versions.id FROM versions
             WHERE formula_items.accord_id = versions.accord_id"

    change_column_null :formula_items, :version_id, false
    remove_reference :formula_items, :formulable, polymorphic: true
    remove_reference :formula_items, :accord
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
