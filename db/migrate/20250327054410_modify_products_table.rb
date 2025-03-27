class ModifyProductsTable < ActiveRecord::Migration[8.0]
  def change
    # Remove existing columns that don't match the new schema
    remove_column :products, :code, :string
    remove_column :products, :packaged, :boolean
    remove_column :products, :diameter, :decimal
    remove_column :products, :length, :decimal
    remove_column :products, :description, :string
    remove_column :products, :long_description, :text
    remove_column :products, :weight, :decimal
    remove_column :products, :bundle, :integer
    
    # Add new columns according to the specification
    add_column :products, :sku, :string, null: false
    add_column :products, :description, :text, null: false
    add_column :products, :short_description, :string
    
    # Add foreign keys to reference tables
    add_reference :products, :material, foreign_key: true
    add_reference :products, :material_grade, foreign_key: true
    add_reference :products, :thread_type, foreign_key: true
    add_reference :products, :head_type, foreign_key: true
    add_reference :products, :point_type, foreign_key: true
    add_reference :products, :finish, foreign_key: true
    add_reference :products, :drive_type, foreign_key: true
    
    # Add measurement columns
    add_column :products, :length, :decimal, precision: 10, scale: 3
    add_column :products, :thread_length, :decimal, precision: 10, scale: 3
    add_column :products, :q, :string
    add_column :products, :measurement_system, :string
    add_column :products, :active, :boolean, default: true
    
    # Add unique index on SKU
    add_index :products, :sku, unique: true
    
    # Add composite indexes for performance
    add_index :products, [:material_id, :thread_type_id]
    add_index :products, [:measurement_system, :length]
  end
end
