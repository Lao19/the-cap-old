class AddAdditionalFieldsToQuotes < ActiveRecord::Migration[8.0]
  def change
    add_column :quotes, :internal_notes, :text
    add_column :quotes, :priority, :integer, default: 0
    add_column :quotes, :assigned_employee_id, :integer
    add_column :quotes, :expiration_date, :date
    
    add_index :quotes, :assigned_employee_id
    add_index :quotes, :priority
    add_index :quotes, :expiration_date
  end
end
