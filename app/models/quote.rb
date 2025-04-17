class Quote < ApplicationRecord
  belongs_to :user
  belongs_to :company_profile
  belongs_to :assigned_employee, class_name: 'User', optional: true
  has_many :quote_items, dependent: :destroy
  has_many :products, through: :quote_items
  
  accepts_nested_attributes_for :quote_items, allow_destroy: true
  
  enum :status, {
    submitted: 0,
    under_review: 1,
    approved: 2,
    rejected: 3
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
  
  before_validation :generate_reference_number, on: :create
  before_validation :set_default_expiration_date, on: :create
  
  scope :active, -> { where('expiration_date >= ?', Date.current) }
  scope :expired, -> { where('expiration_date < ?', Date.current) }
  scope :assigned_to, ->(employee_id) { where(assigned_employee_id: employee_id) }
  
  def can_be_approved?
    submitted? && assigned_employee.present?
  end
  
  def can_be_rejected?
    submitted? && assigned_employee.present?
  end
  
  def can_be_accepted?
    under_review?
  end
  
  def can_be_declined?
    under_review?
  end
  
  def expired?
    expiration_date < Date.current
  end
  
  def total
    quote_items.sum { |item| (item.price || 0) * item.quantity }
  end
  
  def status_color
    case status
    when 'submitted' then 'info'
    when 'under_review' then 'warning'
    when 'approved' then 'success'
    when 'rejected' then 'danger'
    else 'secondary'
    end
  end
  
  def priority_color
    case priority
    when 'low' then 'secondary'
    when 'medium' then 'info'
    when 'high' then 'warning'
    when 'urgent' then 'danger'
    else 'secondary'
    end
  end
  
  private
  
  def generate_reference_number
    return if reference_number.present?
    
    year = Time.current.year
    last_quote = Quote.where('reference_number LIKE ?', "Q-#{year}-%").order(:reference_number).last
    
    if last_quote
      number = last_quote.reference_number.split('-').last.to_i + 1
    else
      number = 1
    end
    
    self.reference_number = "Q-#{year}-#{number.to_s.rjust(3, '0')}"
  end
  
  def set_default_expiration_date
    self.expiration_date ||= 30.days.from_now.to_date
  end
end 