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
  has_many :quote_items, dependent: :destroy
  
  validates :sku, presence: true, uniqueness: true
  validates :description, presence: true
  validates :length, :thread_length, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
  enum :measurement_system, { inch: 0, metric: 1 }
  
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

  def specifications
    specs = []
    specs << "#{material.name}" if material
    specs << "#{material_grade.name}" if material_grade
    specs << "#{thread_type.name}" if thread_type
    specs << "#{head_type.name}" if head_type
    specs << "#{point_type.name}" if point_type
    specs << "#{finish.name}" if finish
    specs << "#{drive_type.name}" if drive_type
    specs << "#{length} #{measurement_system == 'inch' ? 'in' : 'mm'}" if length
    specs << "#{thread_length} #{measurement_system == 'inch' ? 'in' : 'mm'} thread" if thread_length
    
    specs.join(" • ")
  end
end 