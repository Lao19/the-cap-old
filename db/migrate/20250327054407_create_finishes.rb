class CreateFinishes < ActiveRecord::Migration[8.0]
  def change
    create_table :finishes do |t|
      t.string :name, null: false
      t.string :code

      t.timestamps
    end
  end
end
