class CreateMaterialGrades < ActiveRecord::Migration[8.0]
  def change
    create_table :material_grades do |t|
      t.string :name, null: false
      t.references :material, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :material_grades, :material_id
  end
end
