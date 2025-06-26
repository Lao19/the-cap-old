class AddAssignedSellerToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :assigned_seller, :string
  end
end
