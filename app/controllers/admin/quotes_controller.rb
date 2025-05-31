class Admin::QuotesController < Admin::BaseController
  before_action :set_quote, only: [:show, :edit, :update, :approve, :reject]
  
  # Items per page for pagination
  PER_PAGE = 20
  
  def index
    @quotes = Quote.all
    
    # Apply filters if present
    @quotes = @quotes.where(status: params[:status]) if params[:status].present?
    @quotes = @quotes.where(priority: params[:priority]) if params[:priority].present?
    @quotes = @quotes.where(assigned_employee_id: params[:assigned_to]) if params[:assigned_to].present?
    
    # Get total count for pagination
    @total_count = @quotes.count
    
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
      respond_to do |format|
        format.html { redirect_to admin_quote_path(@quote), notice: 'Quote was successfully updated.' }
        format.turbo_stream { 
          flash.now[:notice] = 'Quote was successfully updated.'
          render turbo_stream: [
            turbo_stream.replace(
              "quote_#{@quote.id}", 
              partial: 'admin/quotes/quote', 
              locals: { quote: @quote }
            ),
            turbo_stream.replace(
              "quote_actions_#{@quote.id}",
              partial: 'admin/quotes/actions',
              locals: { quote: @quote }
            ),
            turbo_stream.replace(
              "flash",
              partial: "shared/flash"
            )
          ]
        }
      end
    else
      @employees = User.where(role: :employee)
      render :show, status: :unprocessable_entity
    end
  end
  
  def approve
    if @quote.can_be_approved?
      @quote.under_review!
      # Send email to customer
      # QuoteMailer.quote_under_review(@quote).deliver_later
      redirect_to admin_quote_path(@quote), notice: 'Quote is now under review.'
    else
      redirect_to admin_quote_path(@quote), alert: 'Quote cannot be approved at this time.'
    end
  end
  
  def reject
    if @quote.can_be_rejected?
      @quote.rejected!
      # Send email to customer
      # QuoteMailer.quote_rejected(@quote).deliver_later
      redirect_to admin_quote_path(@quote), notice: 'Quote was successfully rejected.'
    else
      redirect_to admin_quote_path(@quote), alert: 'Quote cannot be rejected at this time.'
    end
  end
  
  private
  
  def set_quote
    @quote = Quote.includes(quote_items: :product).find(params[:id])
  end
  
  def quote_params
    params.require(:quote).permit(
      :priority,
      :expiration_date,
      :internal_notes,
      :assigned_employee_id,
      quote_items_attributes: [:id, :price, :quantity]
    )
  end
end 