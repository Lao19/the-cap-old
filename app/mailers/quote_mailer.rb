class QuoteMailer < ApplicationMailer
  def quote_approved(quote)
    @quote = quote
    @customer = quote.user
    @company = quote.company_profile
    
    mail(
      to: @customer.email,
      subject: "Your Quote #{@quote.reference_number} has been approved"
    )
  end
  
  def quote_rejected(quote)
    @quote = quote
    @customer = quote.user
    @company = quote.company_profile
    
    mail(
      to: @customer.email,
      subject: "Your Quote #{@quote.reference_number} has been rejected"
    )
  end
end 