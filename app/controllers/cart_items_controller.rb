class CartItemsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_cart
  before_action :set_cart_item, only: [:update, :destroy]

  def create
    if params[:items].present?
      # Handle bulk addition
      @cart_items = []
      params[:items].each do |item_params|
        next if item_params[:quantity].blank? || item_params[:quantity].to_i <= 0
        @cart_items << @cart.cart_items.build(
          product_id: item_params[:product_id],
          quantity: item_params[:quantity]
        )
      end

      if @cart_items.any? && @cart_items.all?(&:save)
        redirect_to(request.referer || catalog_index_path, notice: "Successfully added #{@cart_items.size} items to cart.")
      else
        redirect_to(request.referer || catalog_index_path, alert: 'No items were added to cart. Please enter quantities for the items you want to add.')
      end
    else
      # Handle single item addition
      @cart_item = @cart.cart_items.build(cart_item_params)
      
      if @cart_item.save
        redirect_to(request.referer || catalog_index_path, notice: "Item was successfully added to cart.")
      else
        redirect_to(request.referer || catalog_index_path, alert: 'Failed to add item to cart.')
      end
    end
  end

  def update
    if @cart_item.update(cart_item_params)
      redirect_to cart_path, notice: 'Item was successfully updated.'
    else
      redirect_to cart_path, alert: 'Failed to update item.'
    end
  end

  def destroy
    @cart_item.destroy
    redirect_to cart_path, notice: 'Item was successfully removed from cart.'
  end

  private

  def set_cart
    @cart = current_user.cart || current_user.create_cart
  end

  def set_cart_item
    @cart_item = @cart.cart_items.find(params[:id])
  end

  def cart_item_params
    params.require(:cart_item).permit(:product_id, :quantity)
  end
end 