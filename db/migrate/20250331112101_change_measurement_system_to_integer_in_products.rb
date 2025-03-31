class ChangeMeasurementSystemToIntegerInProducts < ActiveRecord::Migration[8.0]
  def change
    remove_column :products, :measurement_system, :string
    add_column :products, :measurement_system, :integer
  end
end
