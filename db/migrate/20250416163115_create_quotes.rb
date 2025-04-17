class CreateQuotes < ActiveRecord::Migration[8.0]
  def change
    create_table :quotes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :company_profile, null: false, foreign_key: true
      t.string :reference_number, null: false
      t.integer :status, null: false, default: 0
      t.text :notes
      t.timestamps
    end
    
    add_index :quotes, :reference_number, unique: true
  end
end
