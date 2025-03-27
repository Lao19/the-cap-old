class Product < ApplicationRecord
  belongs_to :material, optional: true
  belongs_to :material_grade, optional: true
  belongs_to :thread_type, optional: true
  belongs_to :head_type, optional: true
  belongs_to :point_type, optional: true
  belongs_to :finish, optional: true
  belongs_to :drive_type, optional: true
  
  has_many :product_categories, dependent: :destroy
  has_many :categories, through: :product_categories
  
  validates :sku, presence: true, uniqueness: true
  validates :description, presence: true
  validates :length, :thread_length, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
  enum measurement_system: { inch: "INCH", metric: "METRIC" }
  
  scope :active, -> { where(active: true) }
  
  def full_name
    short_description.presence || description
  end
  
  # Validations
  validates :code, presence: true, uniqueness: true
  validates :diameter, :weight, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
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