class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :quote, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :company_profile, null: false, foreign_key: true
      t.integer :status
      t.string :reference_number
      t.text :notes
      t.text :internal_notes

      t.timestamps
    end
  end
end
