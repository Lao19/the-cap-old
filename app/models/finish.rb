class Finish < ApplicationRecord
  has_many :products
  
  validates :name, presence: true
end 