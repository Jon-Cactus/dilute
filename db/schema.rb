# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_17_064100) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accords", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_accords_on_user_id"
  end

  create_table "folders", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "name"], name: "index_folders_on_user_id_and_name", unique: true
  end

  create_table "formula_items", force: :cascade do |t|
    t.bigint "ingredient_id"
    t.string "section", null: false
    t.integer "position", default: 0, null: false
    t.decimal "dilution", precision: 7, scale: 4
    t.decimal "weight", precision: 10, scale: 4
    t.boolean "mixed", default: false, null: false
    t.string "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "version_id", null: false
    t.bigint "accord_version_id"
    t.index ["accord_version_id"], name: "index_formula_items_on_accord_version_id"
    t.index ["ingredient_id"], name: "index_formula_items_on_ingredient_id"
    t.index ["version_id"], name: "index_formula_items_on_version_id"
    t.check_constraint "dilution >= 0::numeric AND dilution <= 100::numeric", name: "formula_items_dilution_range"
    t.check_constraint "weight >= 0::numeric", name: "formula_items_weight_positive"
  end

  create_table "ingredients", force: :cascade do |t|
    t.bigint "user_id"
    t.string "name", null: false
    t.decimal "default_dilution", precision: 7, scale: 4
    t.decimal "ifra_limit", precision: 7, scale: 4
    t.string "ifra_group"
    t.string "ifra_note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "user_id, lower((name)::text)", name: "index_ingredients_on_user_and_lower_name", unique: true, nulls_not_distinct: true
    t.index ["user_id"], name: "index_ingredients_on_user_id"
  end

  create_table "perfumes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "folder_id"
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["folder_id"], name: "index_perfumes_on_folder_id"
    t.index ["user_id"], name: "index_perfumes_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index "lower((username)::text)", name: "index_users_on_lower_username", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "versions", force: :cascade do |t|
    t.bigint "perfume_id"
    t.bigint "accord_id"
    t.string "name", null: false
    t.date "formulated_on"
    t.text "description"
    t.text "notes"
    t.text "result"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["accord_id"], name: "index_versions_on_accord_id"
    t.index ["perfume_id"], name: "index_versions_on_perfume_id"
  end

  add_foreign_key "accords", "users"
  add_foreign_key "folders", "users"
  add_foreign_key "formula_items", "ingredients"
  add_foreign_key "formula_items", "versions"
  add_foreign_key "formula_items", "versions", column: "accord_version_id"
  add_foreign_key "ingredients", "users"
  add_foreign_key "perfumes", "folders", on_delete: :nullify
  add_foreign_key "perfumes", "users"
  add_foreign_key "versions", "accords"
  add_foreign_key "versions", "perfumes"
end
