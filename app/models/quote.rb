class Quote < ApplicationRecord
  belongs_to :user
  belongs_to :company_profile
  belongs_to :assigned_employee, class_name: 'User', optional: true
  has_many :quote_items, dependent: :destroy
  has_many :products, through: :quote_items
  has_one :order, dependent: :nullify
  
  accepts_nested_attributes_for :quote_items, allow_destroy: true
  
  enum :status, {
    draft: 0,
    submitted: 1,
    under_review: 2,
    approved: 3,
    rejected: 4,
    converted_to_order: 5
  }
  
  enum :priority, {
    low: 0,
    medium: 1,
    high: 2,
    urgent: 3
  }
  
  validates :reference_number, presence: true, uniqueness: true
  validates :user_id, presence: true
  validates :status, presence: true
  validates :priority, presence: true
  validates :expiration_date, presence: true
  validates :company_profile_id, presence: true
  
  before_validation :generate_reference_number, on: :create
  before_validation :set_default_expiration_date, on: :create
  before_validation :set_company_profile_from_user, on: :create
  
  scope :active, -> { where('expiration_date >= ?', Date.current) }
  scope :expired, -> { where('expiration_date < ?', Date.current) }
  scope :assigned_to, ->(employee_id) { where(assigned_employee_id: employee_id) }
  scope :not_converted, -> { where.not(status: :converted_to_order) }
  
  def total
    quote_items.sum(&:total)
  end
  
  def status_color
    case status
    when 'draft' then 'secondary'
    when 'submitted' then 'primary'
    when 'under_review' then 'warning'
    when 'approved' then 'success'
    when 'rejected' then 'danger'
    when 'converted_to_order' then 'info'
    else 'secondary'
    end
  end
  
  def priority_color
    case priority
    when 'low' then 'secondary'
    when 'medium' then 'primary'
    when 'high' then 'warning'
    when 'urgent' then 'danger'
    else 'secondary'
    end
  end
  
  def can_be_approved?
    submitted? || under_review?
  end
  
  def can_be_rejected?
    submitted? || under_review?
  end
  
  def can_be_accepted?
    under_review?
  end
  
  def can_be_declined?
    under_review?
  end
  
  def can_be_converted_to_order?
    approved? && !order.present?
  end
  
  def convert_to_order
    return false unless can_be_converted_to_order?
    
    transaction do
      # Create the order
      order = Order.create!(
        quote: self,
        user: user,
        company_profile: company_profile,
        assigned_employee: assigned_employee,
        status: :processing,
        notes: notes,
        internal_notes: internal_notes
      )

      # Create order items from quote items
      quote_items.each do |quote_item|
        order.order_items.create!(
          product: quote_item.product,
          quantity: quote_item.quantity,
          price: quote_item.price
        )
      end

      # Update quote status
      update!(status: :converted_to_order)
    end
  end
  
  def expired?
    expiration_date < Date.current
  end
  
  def all_items_priced?
    quote_items.all? { |item| item.price.present? && item.price > 0 }
  end
  
  def can_be_approved_by_admin?
    submitted? && assigned_employee.present? && all_items_priced? && company_profile.present?
  end
  
  private
  
  def generate_reference_number
    loop do
      self.reference_number = "Q#{Time.current.strftime('%Y%m%d')}#{SecureRandom.hex(3).upcase}"
      break unless self.class.exists?(reference_number: reference_number)
    end
  end
  
  def set_default_expiration_date
    self.expiration_date ||= 30.days.from_now.to_date
  end

  def set_company_profile_from_user
    return unless user_id.present?
    self.company_profile_id = user.company_profile&.id
  end
end 