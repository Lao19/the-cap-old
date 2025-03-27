class MaterialGrade < ApplicationRecord
  belongs_to :material
  has_many :products
  
  validates :name, presence: true
end 