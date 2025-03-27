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
  
  def to_param
    sku
  end
  
  def display_name
    "#{sku} - #{short_description || description}"
  end
end 