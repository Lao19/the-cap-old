class Product < ApplicationRecord
  # Validations
  validates :code, presence: true, uniqueness: true
  validates :description, presence: true
  
  # Numeric validations
  validates :diameter, :length, :weight, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :bundle, numericality: { only_integer: true, greater_than: 0 }
  
  # Scopes
  scope :packaged, -> { where(packaged: true) }
  scope :unpackaged, -> { where(packaged: false) }
  
  # Methods
  def dimensions
    "#{diameter}mm x #{length}mm"
  end
  
  def to_param
    code
  end
  
  def display_name
    "#{code} - #{description}"
  end
end 