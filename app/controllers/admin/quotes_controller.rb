require "csv"

class Admin::QuotesController < Admin::BaseController
  before_action :set_quote, only: [ :show, :edit, :update, :approve, :reject, :add_product, :remove_product ]

  # Items per page for pagination
  PER_PAGE = 20

  def index
    @quotes = Quote.includes(:user, :company_profile, :assigned_employee)

    # Apply search if present
    if params[:search].present?
      search_term = "%#{params[:search].downcase}%"
      @quotes = @quotes.joins(:user, :company_profile)
        .where(
          "LOWER(quotes.reference_number) LIKE ? OR LOWER(company_profiles.company_name) LIKE ? OR LOWER(users.email) LIKE ? OR LOWER(users.company_identifier) LIKE ?",
          search_term, search_term, search_term, search_term
        )
    end

    # Apply filters if present
    @quotes = @quotes.where(status: params[:status]) if params[:status].present?
    @quotes = @quotes.where(priority: params[:priority]) if params[:priority].present?
    @quotes = @quotes.where(assigned_employee_id: params[:assigned_to]) if params[:assigned_to].present?

    # Date range filters
    if params[:date_from].present?
      @quotes = @quotes.where("quotes.created_at >= ?", params[:date_from])
    end
    if params[:date_to].present?
      @quotes = @quotes.where("quotes.created_at <= ?", params[:date_to])
    end

    # Get total count for pagination
    @total_count = @quotes.count

    # Sort by created_at ascending (earliest to oldest)
    @quotes = @quotes.order(created_at: :desc)

    # Calculate pagination
    @page = (params[:page] || 1).to_i
    @total_pages = (@total_count.to_f / PER_PAGE).ceil

    # Apply pagination
    @quotes = @quotes.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)

    # Load employees for filter
    @employees = User.where(role: :employee)
  end

  def show
    @employees = User.where(role: :employee)
  end

  def update
    if @quote.update(quote_params)
      flash[:notice] = "La cotización se actualizó exitosamente."
      redirect_to admin_quote_path(@quote)
    else
      @employees = User.where(role: :employee)
      flash.now[:alert] = "Error al actualizar la cotización."
      render :show, status: :unprocessable_entity
    end
  end

  def approve
    if @quote.can_be_approved?
      @quote.under_review!
      # Send email to customer
      # QuoteMailer.quote_under_review(@quote).deliver_later
      redirect_to admin_quote_path(@quote), notice: "La cotización se encuentra bajo revisión."
    else
      redirect_to admin_quote_path(@quote), alert: "La cotización no puede ser aprobada en este momento."
    end
  end

  def reject
    if @quote.can_be_rejected?
      @quote.rejected!
      # Send email to customer
      # QuoteMailer.quote_rejected(@quote).deliver_later
      redirect_to admin_quote_path(@quote), notice: "La cotización se rechazó exitosamente."
    else
      redirect_to admin_quote_path(@quote), alert: "La cotización no puede ser rechazada en este momento."
    end
  end

  def add_product
    sku = params[:sku]
    quantity = params[:quantity].to_i || 1

    product = Product.find_by(sku: sku)

    if product
      @quote.quote_items.create!(
        product: product,
        quantity: quantity
      )
      flash[:notice] = "Producto agregado exitosamente."
    else
      flash[:alert] = "Producto con SKU #{sku} no encontrado."
    end

    redirect_to edit_admin_quote_path(@quote)
  end

  def remove_product
    quote_item = @quote.quote_items.find(params[:quote_item_id])
    quote_item.destroy
    flash[:notice] = "Producto eliminado exitosamente."
    redirect_to edit_admin_quote_path(@quote)
  end

  def new
    @quote = Quote.new
    @customers = User.where(role: :customer).includes(:company_profile).select { |u| u.company_profile.present? }
    @employees = User.where(role: :employee)
  end

  def create
    @quote = Quote.new(quote_params)
    @quote.status = :draft # Set as draft initially
    @quote.priority = :medium # Default priority

    if @quote.save
      redirect_to edit_admin_quote_path(@quote), notice: "La cotización se creó exitosamente. Ahora puedes agregar productos."
    else
      @customers = User.where(role: :customer).includes(:company_profile).select { |u| u.company_profile.present? }
      @employees = User.where(role: :employee)
      flash.now[:alert] = "Error al crear la cotización: " + @quote.errors.full_messages.join(", ")
      render :new, status: :unprocessable_entity
    end
  end

  # Download quote as CSV (customer id, product skus, quantities)
  def download_csv
    quote = Quote.includes(:user, quote_items: :product).find(params[:id])
    customer_id = quote.user.company_identifier.present? ? quote.user.company_identifier : quote.user.email
    csv_data = CSV.generate(headers: true) do |csv|
      csv << [ "ID de cliente", "SKU", "cantidad" ]
      quote.quote_items.each do |item|
        csv << [ customer_id, item.product.sku, item.quantity ]
      end
    end
    send_data csv_data, filename: "quote_#{quote.reference_number}.csv", type: "text/csv"
  end

  private

  def set_quote
    @quote = Quote.includes(quote_items: :product).find(params[:id])
  end

  def quote_params
    params.require(:quote).permit(
      :user_id,
      :assigned_employee_id,
      :priority,
      :expiration_date,
      :internal_notes,
      quote_items_attributes: [ :id, :product_id, :price, :quantity, :_destroy ]
    )
  end
end
