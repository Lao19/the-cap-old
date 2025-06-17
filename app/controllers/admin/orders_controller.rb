class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: [:show, :ship, :deliver, :cancel]
  
  # Items per page for pagination
  PER_PAGE = 20
  
  def index
    @orders = Order.all
    
    # Apply filters if present
    @orders = @orders.where(status: params[:status]) if params[:status].present?
    
    # Get total count for pagination
    @total_count = @orders.count
    
    # Calculate pagination
    @page = (params[:page] || 1).to_i
    @total_pages = (@total_count.to_f / PER_PAGE).ceil
    
    # Apply pagination
    @orders = @orders.includes(:company_profile, :user, :quote)
                    .order(created_at: :desc)
                    .limit(PER_PAGE)
                    .offset((@page - 1) * PER_PAGE)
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