require "csv"

class QuoteMailer < ApplicationMailer
  def quote_approved(quote)
    @quote = quote
    @customer = quote.user
    @company = quote.company_profile
    
    mail(
      to: @customer.email,
      subject: "Tu Cotización #{@quote.reference_number} ha sido Aprobada"
    )
  end
  
  def quote_rejected(quote)
    @quote = quote
    @customer = quote.user
    @company = quote.company_profile
    
    mail(
      to: @customer.email,
      subject: "Tu Cotización #{@quote.reference_number} ha sido Rechazada"
    )
  end

  def quote_received(quote)
    @quote = quote
    @customer = quote.user
    @company = quote.company_profile
    
    mail(
      to: @customer.email,
      subject: "Cotización #{@quote.reference_number} Recibida - Estamos Revisando tu Solicitud"
    )
  end

  def quote_notification(quote)
    @quote = quote
    @customer = quote.user
    @company = quote.company_profile
    @seller_email = quote.user.assigned_seller
    
    # Generate CSV attachment
    csv_data = generate_quote_csv(quote)
    
    attachments["cotizacion_#{quote.reference_number}.csv"] = {
      mime_type: 'text/csv',
      content: csv_data
    }
    
    mail(
      to: @seller_email,
      subject: "Nueva Solicitud de Cotización #{@quote.reference_number} - #{@company.company_name}"
    )
  end

  private

  def generate_quote_csv(quote)
    customer_id = quote.user.company_identifier.present? ? quote.user.company_identifier : quote.user.email
    
    CSV.generate(headers: true) do |csv|
      csv << ["ID del Cliente", "SKU del Producto", "Cantidad"]
      quote.quote_items.each do |item|
        csv << [customer_id, item.product.sku, item.quantity]
      end
    end
  end
end 