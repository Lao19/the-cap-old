class QuoteItem < ApplicationRecord
  belongs_to :quote
  belongs_to :product
  
  validates :quote_id, presence: true
  validates :product_id, presence: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
end 