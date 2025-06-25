class Application < ApplicationRecord
  enum :status, {
    pending: 0,
    approved: 1,
    rejected: 2
  }

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :company_name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true
  validates :status, presence: true

  scope :pending, -> { where(status: :pending) }
  scope :approved, -> { where(status: :approved) }
  scope :rejected, -> { where(status: :rejected) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def status_color
    case status
    when 'pending' then 'warning'
    when 'approved' then 'success'
    when 'rejected' then 'danger'
    else 'secondary'
    end
  end

  def approve!
    return false if approved?
    
    transaction do
      # Generate a temporary password
      temp_password = SecureRandom.hex(8)
      
      # Create user account
      user = User.create!(
        email: email,
        password: temp_password,
        password_confirmation: temp_password,
        role: :customer,
        company_identifier: company_name.parameterize
      )

      # Create company profile with minimal info
      user.create_company_profile!(
        company_name: company_name,
        contact_name: full_name,
        email: email,
        phone: phone,
        address: "To be completed",
        city: "To be completed", 
        state: "To be completed",
        zip_code: "To be completed",
        country: "To be completed"
      )

      # Update application status
      update!(status: :approved)

      # Send welcome email with credentials
      ApplicationMailer.welcome_email(user, temp_password).deliver_now
    end
  rescue => e
    Rails.logger.error "Failed to approve application #{id}: #{e.message}"
    false
  end

  def reject!
    update!(status: :rejected)
  end
end
