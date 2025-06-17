class Order < ApplicationRecord
  belongs_to :quote
  belongs_to :user
  belongs_to :company_profile
  belongs_to :assigned_employee, class_name: 'User', optional: true
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  enum :status, {
    processing: 0,
    shipped: 1,
    delivered: 2,
    cancelled: 3
  }

  validates :reference_number, presence: true, uniqueness: true
  validates :user_id, presence: true
  validates :company_profile_id, presence: true
  validates :status, presence: true

  before_validation :generate_reference_number, on: :create

  def total
    order_items.sum(&:total)
  end

  def status_color
    case status
    when 'processing' then 'primary'
    when 'shipped' then 'info'
    when 'delivered' then 'success'
    when 'cancelled' then 'danger'
    else 'secondary'
    end
  end

  def can_be_cancelled?
    processing? || shipped?
  end

  private

  def generate_reference_number
    loop do
      self.reference_number = "O#{Time.current.strftime('%Y%m%d')}#{SecureRandom.hex(3).upcase}"
      break unless self.class.exists?(reference_number: reference_number)
    end
  end
end
