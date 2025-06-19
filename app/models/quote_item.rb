class QuoteItem < ApplicationRecord
  belongs_to :quote
  belongs_to :product
  
  validates :quote_id, presence: true
  validates :product_id, presence: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  def total
    (price || 0) * quantity
  end
end 