class CreateMaterials < ActiveRecord::Migration[8.0]
  def change
    create_table :materials do |t|
      t.string :name, null: false
      t.string :code

      t.timestamps
    end
  end
end
