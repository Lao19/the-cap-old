class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :code, null: false, index: { unique: true }
      t.boolean :packaged, default: false
      t.decimal :diameter, precision: 10, scale: 2
      t.decimal :length, precision: 10, scale: 2
      t.string :description, null: false
      t.text :long_description
      t.decimal :weight, precision: 10, scale: 2
      t.integer :bundle, default: 1

      t.timestamps
    end
  end
end
