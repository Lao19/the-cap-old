class Material < ApplicationRecord
  has_many :material_grades, dependent: :destroy
  has_many :products
  
  validates :name, presence: true
end 