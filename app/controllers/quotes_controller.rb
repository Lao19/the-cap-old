class QuotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_cart, only: [ :new, :create ]
  before_action :set_quote, only: [ :show, :destroy, :accept, :decline, :create_order ]
  before_action :require_company_profile, only: [ :new, :create ]

  def index
    @quotes = current_user.quotes
                        .includes(:company_profile)
                        .where.not(status: :draft)
                        .order(created_at: :desc)
  end

  def show
    @quote_items = @quote.quote_items.includes(:product)
  end

  def new
    if @cart.cart_items.empty?
      redirect_to cart_path, alert: "Tu carrito está vacío! Explora nuestro catálogo para hacer tu pedido."
      return
    end

    @quote = Quote.new
    @company_profile = current_user.company_profile || current_user.build_company_profile
  end

  def create
    @quote = current_user.quotes.build(quote_params)
    @quote.company_profile = current_user.company_profile || current_user.create_company_profile(company_profile_params)
    @quote.status = :submitted # Set status to submitted by default

    if @quote.save
      # Convert cart items to quote items
      @cart.cart_items.each do |cart_item|
        quote_item = @quote.quote_items.create!(
          product: cart_item.product,
          quantity: cart_item.quantity
        )
      end

      # Clear the cart
      @cart.cart_items.destroy_all

      # Send emails with error handling
      send_quote_emails(@quote)

      redirect_to root_path, notice: "Tu cotización fue enviada! Recibirás respuesta en breve."
    else
      @company_profile = current_user.company_profile || current_user.build_company_profile
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @quote.destroy
    redirect_to quotes_path, alert: "Tu cotización fue eliminada."
  end

  def accept
    if @quote.can_be_accepted?
      @quote.approved!
      redirect_to @quote, notice: "Tu cotización fue aprobada."
    else
      redirect_to @quote, alert: "No fue posible aceptar la cotización."
    end
  end

  def decline
    if @quote.can_be_declined?
      @quote.rejected!
      redirect_to @quote, notice: "Tu cotización fue rechazada."
    else
      redirect_to @quote, alert: "No fue posible rechazar la cotización."
    end
  end

  def create_order
    if @quote.can_be_converted_to_order?
      if @quote.convert_to_order
        redirect_to order_path(@quote.order), notice: "Order was successfully created from quote."
      else
        redirect_to @quote, alert: "Unable to create order from quote."
      end
    else
      redirect_to @quote, alert: "Quote cannot be converted to order at this time."
    end
  end

  private

  def set_cart
    @cart = current_user.cart || current_user.create_cart
  end

  def set_quote
    @quote = current_user.quotes.find(params[:id])
    if @quote.draft?
      redirect_to quotes_path, alert: "Esta cotización no está disponible."
    end
  end

  def require_company_profile
    unless current_user.company_profile
      redirect_to edit_company_profile_path(return_to: new_quote_path), alert: "Por favor, completa tu perfil de compañía para solicitar tu cotización."
    end
  end

  def send_quote_emails(quote)
    # Send confirmation email to customer
    begin
      QuoteMailer.quote_received(quote).deliver_later
    rescue => e
      Rails.logger.error "Error al enviar el correo electrónico de confirmación de cotización para la cotización #{quote.reference_number}: #{e.message}"
    end

    # Send notification email to assigned seller (if assigned)
    if current_user.assigned_seller.present?
      begin
        QuoteMailer.quote_notification(quote).deliver_later
      rescue => e
        Rails.logger.error "Error al enviar el correo electrónico de notificación de cotización para la cotización #{quote.reference_number}: #{e.message}"
      end
    end
  end

  def quote_params
    params.require(:quote).permit(:notes)
  end

  def company_profile_params
    params.require(:company_profile).permit(
      :company_name, :contact_name, :email, :phone,
      :address, :city, :state, :zip_code, :country
    )
  end
end
