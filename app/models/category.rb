class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :subcategories, class_name: "Category", foreign_key: "parent_id", dependent: :destroy

  has_many :product_categories, dependent: :destroy
  has_many :products, through: :product_categories

  has_many_attached :images do |attachable|
    attachable.variant :thumb, resize_to_limit: [ 160, 120 ]  # 4:3 ratio for thumbnails
    attachable.variant :small, resize_to_limit: [ 200, 150 ] # Nueva variante para pantallas pequeñas/medianas
    attachable.variant :medium, resize_to_limit: [ 320, 240 ] # 4:3 ratio for grid display
    attachable.variant :large, resize_to_limit: [ 640, 480 ]  # 4:3 ratio for larger displays
  end

  validates :name, presence: true

  scope :visible, -> { where(is_visible: true) }
  scope :root_categories, -> { where(parent_id: nil) } # Use parent_id for now

  def self.hierarchical_options
    root_categories.flat_map do |root|
      [ [ root.name, root.id ] ] + root.subcategories.map { |sub| [ [ "-- #{sub.name}", sub.id ] ] }
    end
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
