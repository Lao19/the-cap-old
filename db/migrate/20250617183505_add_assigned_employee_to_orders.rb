class AddAssignedEmployeeToOrders < ActiveRecord::Migration[8.0]
  def change
    add_reference :orders, :assigned_employee, null: true, foreign_key: { to_table: :users }
  end
end
