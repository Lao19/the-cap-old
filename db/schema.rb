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

ActiveRecord::Schema[8.0].define(version: 2025_06_25_184916) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "applications", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.string "company_name"
    t.string "email"
    t.string "phone"
    t.integer "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "cart_items", force: :cascade do |t|
    t.integer "cart_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["product_id"], name: "index_cart_items_on_product_id"
  end

  create_table "carts", force: :cascade do |t|
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_carts_on_user_id"
  end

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

  create_table "company_profiles", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "company_name", null: false
    t.string "contact_name", null: false
    t.string "email", null: false
    t.string "phone", null: false
    t.string "address", null: false
    t.string "city", null: false
    t.string "state", null: false
    t.string "zip_code", null: false
    t.string "country", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_company_profiles_on_user_id"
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

  create_table "order_items", force: :cascade do |t|
    t.integer "order_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity"
    t.decimal "price"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "orders", force: :cascade do |t|
    t.integer "quote_id", null: false
    t.integer "user_id", null: false
    t.integer "company_profile_id", null: false
    t.integer "status"
    t.string "reference_number"
    t.text "notes"
    t.text "internal_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "assigned_employee_id"
    t.index ["assigned_employee_id"], name: "index_orders_on_assigned_employee_id"
    t.index ["company_profile_id"], name: "index_orders_on_company_profile_id"
    t.index ["quote_id"], name: "index_orders_on_quote_id"
    t.index ["user_id"], name: "index_orders_on_user_id"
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

  create_table "product_imports", force: :cascade do |t|
    t.integer "status", default: 0, null: false
    t.integer "processed_count"
    t.integer "error_count"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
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
    t.boolean "active", default: true
    t.integer "measurement_system"
    t.string "length_str"
    t.string "thread_length_str"
    t.string "diameter_str"
    t.index ["drive_type_id"], name: "index_products_on_drive_type_id"
    t.index ["finish_id"], name: "index_products_on_finish_id"
    t.index ["head_type_id"], name: "index_products_on_head_type_id"
    t.index ["length"], name: "index_products_on_measurement_system_and_length"
    t.index ["material_grade_id"], name: "index_products_on_material_grade_id"
    t.index ["material_id", "thread_type_id"], name: "index_products_on_material_id_and_thread_type_id"
    t.index ["material_id"], name: "index_products_on_material_id"
    t.index ["point_type_id"], name: "index_products_on_point_type_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
    t.index ["thread_type_id"], name: "index_products_on_thread_type_id"
  end

  create_table "quote_items", force: :cascade do |t|
    t.integer "quote_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "price", precision: 10, scale: 2
    t.index ["product_id"], name: "index_quote_items_on_product_id"
    t.index ["quote_id"], name: "index_quote_items_on_quote_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "company_profile_id", null: false
    t.string "reference_number", null: false
    t.integer "status", default: 0, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "internal_notes"
    t.integer "priority", default: 0
    t.integer "assigned_employee_id"
    t.date "expiration_date"
    t.index ["assigned_employee_id"], name: "index_quotes_on_assigned_employee_id"
    t.index ["company_profile_id"], name: "index_quotes_on_company_profile_id"
    t.index ["expiration_date"], name: "index_quotes_on_expiration_date"
    t.index ["priority"], name: "index_quotes_on_priority"
    t.index ["reference_number"], name: "index_quotes_on_reference_number", unique: true
    t.index ["user_id"], name: "index_quotes_on_user_id"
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
    t.integer "sign_in_count"
    t.datetime "last_sign_in_at"
    t.datetime "current_sign_in_at"
    t.string "last_sign_in_ip"
    t.string "current_sign_in_ip"
    t.string "company_identifier"
    t.string "assigned_seller"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "products"
  add_foreign_key "carts", "users"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "company_profiles", "users"
  add_foreign_key "material_grades", "materials"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "company_profiles"
  add_foreign_key "orders", "quotes"
  add_foreign_key "orders", "users"
  add_foreign_key "orders", "users", column: "assigned_employee_id"
  add_foreign_key "product_categories", "categories"
  add_foreign_key "product_categories", "products"
  add_foreign_key "products", "drive_types"
  add_foreign_key "products", "finishes"
  add_foreign_key "products", "head_types"
  add_foreign_key "products", "material_grades"
  add_foreign_key "products", "materials"
  add_foreign_key "products", "point_types"
  add_foreign_key "products", "thread_types"
  add_foreign_key "quote_items", "products"
  add_foreign_key "quote_items", "quotes"
  add_foreign_key "quotes", "company_profiles"
  add_foreign_key "quotes", "users"
end
