class Material < ApplicationRecord
  has_many :products, dependent: :restrict_with_exception
  has_many :material_grades, dependent: :restrict_with_exception
  
  validates :name, presence: true, uniqueness: true
  validates :code, uniqueness: true, allow_blank: true
end 