class CreatePointTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :point_types do |t|
      t.string :name, null: false

      t.timestamps
    end
  end
end
