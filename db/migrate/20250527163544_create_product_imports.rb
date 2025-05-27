class CreateProductImports < ActiveRecord::Migration[8.0]
  def change
    create_table :product_imports do |t|
      t.integer :status, default: 0, null: false
      t.integer :processed_count
      t.integer :error_count
      t.text :error_message

      t.timestamps
    end
  end
end 