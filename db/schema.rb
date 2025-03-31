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

ActiveRecord::Schema[8.0].define(version: 2025_03_27_054411) do
  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.integer "parent_id"
    t.boolean "is_visible", default: true
    t.integer "display_order", default: 0
    t.string "meta_title"
    t.text "meta_description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_categories_on_parent_id"
  end

  create_table "drive_types", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "finishes", force: :cascade do |t|
    t.string "name", null: false
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "head_types", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "material_grades", force: :cascade do |t|
    t.string "name", null: false
    t.integer "material_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["material_id"], name: "index_material_grades_on_material_id"
  end

  create_table "materials", force: :cascade do |t|
    t.string "name", null: false
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "point_types", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "product_categories", force: :cascade do |t|
    t.integer "product_id", null: false
    t.integer "category_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_product_categories_on_category_id"
    t.index ["product_id", "category_id"], name: "index_product_categories_on_product_id_and_category_id", unique: true
    t.index ["product_id"], name: "index_product_categories_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "sku", null: false
    t.text "description", null: false
    t.string "short_description"
    t.integer "material_id"
    t.integer "material_grade_id"
    t.integer "thread_type_id"
    t.integer "head_type_id"
    t.integer "point_type_id"
    t.integer "finish_id"
    t.integer "drive_type_id"
    t.decimal "length", precision: 10, scale: 3
    t.decimal "thread_length", precision: 10, scale: 3
    t.string "q"
    t.string "measurement_system"
    t.boolean "active", default: true
    t.index ["drive_type_id"], name: "index_products_on_drive_type_id"
    t.index ["finish_id"], name: "index_products_on_finish_id"
    t.index ["head_type_id"], name: "index_products_on_head_type_id"
    t.index ["material_grade_id"], name: "index_products_on_material_grade_id"
    t.index ["material_id", "thread_type_id"], name: "index_products_on_material_id_and_thread_type_id"
    t.index ["material_id"], name: "index_products_on_material_id"
    t.index ["measurement_system", "length"], name: "index_products_on_measurement_system_and_length"
    t.index ["point_type_id"], name: "index_products_on_point_type_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
    t.index ["thread_type_id"], name: "index_products_on_thread_type_id"
  end

  create_table "thread_types", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 0, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "material_grades", "materials"
  add_foreign_key "product_categories", "categories"
  add_foreign_key "product_categories", "products"
  add_foreign_key "products", "drive_types"
  add_foreign_key "products", "finishes"
  add_foreign_key "products", "head_types"
  add_foreign_key "products", "material_grades"
  add_foreign_key "products", "materials"
  add_foreign_key "products", "point_types"
  add_foreign_key "products", "thread_types"
end
