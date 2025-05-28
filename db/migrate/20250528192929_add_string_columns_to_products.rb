class AddStringColumnsToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :length_str, :string
    add_column :products, :thread_length_str, :string
    add_column :products, :diameter_str, :string
  end
end
