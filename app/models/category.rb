class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :subcategories, class_name: "Category", foreign_key: "parent_id", dependent: :destroy
  
  has_many :product_categories, dependent: :destroy
  has_many :products, through: :product_categories
  
  validates :name, presence: true
  
  scope :visible, -> { where(is_visible: true) }
  scope :root_categories, -> { where(parent_id: nil) } # Use parent_id for now
  
  def self.hierarchical_options
    root_categories.map do |root|
      [[root.name, root.id]] + root.subcategories.map { |sub| [["-- #{sub.name}", sub.id]] }
    end.flatten(1)
  end
  
  # Returns all ancestors of the current category
  def ancestors
    result = []
    current = self.parent
    while current
      result << current
      current = current.parent
    end
    result.reverse
  end
  
  def root
    parent ? parent.root : self
  end
end 