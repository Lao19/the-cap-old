class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: [:show, :ship, :deliver, :cancel]
  
  # Items per page for pagination
  PER_PAGE = 20
  
  def index
    @orders = Order.includes(:user, :company_profile, :assigned_employee)
    
    # Apply search if present
    if params[:search].present?
      search_term = "%#{params[:search].downcase}%"
      @orders = @orders.joins(:user, :company_profile)
        .where(
          "LOWER(orders.reference_number) LIKE ? OR LOWER(company_profiles.company_name) LIKE ? OR LOWER(users.email) LIKE ?",
          search_term, search_term, search_term
        )
    end
    
    # Apply filters if present
    @orders = @orders.where(status: params[:status]) if params[:status].present?
    @orders = @orders.where(assigned_employee_id: params[:assigned_to]) if params[:assigned_to].present?
    
    # Date range filters
    if params[:date_from].present?
      @orders = @orders.where("orders.created_at >= ?", params[:date_from])
    end
    if params[:date_to].present?
      @orders = @orders.where("orders.created_at <= ?", params[:date_to])
    end
    
    # Get total count for pagination
    @total_count = @orders.count
    
    # Calculate pagination
    @page = (params[:page] || 1).to_i
    @total_pages = (@total_count.to_f / PER_PAGE).ceil
    
    # Apply pagination and ordering
    @orders = @orders.order(created_at: :desc)
                    .limit(PER_PAGE)
                    .offset((@page - 1) * PER_PAGE)
    
    # Load employees for filter
    @employees = User.where(role: :employee)
  end
  
  def show
    @order = Order.includes(order_items: :product).find(params[:id])
  end
  
  def ship
    if @order.processing?
      @order.shipped!
      redirect_to admin_order_path(@order), notice: 'Order has been marked as shipped.'
    else
      redirect_to admin_order_path(@order), alert: 'Order cannot be marked as shipped at this time.'
    end
  end
  
  def deliver
    if @order.shipped?
      @order.delivered!
      redirect_to admin_order_path(@order), notice: 'Order has been marked as delivered.'
    else
      redirect_to admin_order_path(@order), alert: 'Order cannot be marked as delivered at this time.'
    end
  end
  
  def cancel
    if @order.can_be_cancelled?
      @order.cancelled!
      redirect_to admin_order_path(@order), notice: 'Order has been cancelled.'
    else
      redirect_to admin_order_path(@order), alert: 'Order cannot be cancelled at this time.'
    end
  end
  
  private
  
  def set_order
    @order = Order.find(params[:id])
  end
end 