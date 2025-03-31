class CreateCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.references :parent, null: true, foreign_key: { to_table: :categories }
      t.boolean :is_visible, default: true
      t.integer :display_order, default: 0
      t.string :meta_title
      t.text :meta_description

      t.timestamps
    end
  end
end 