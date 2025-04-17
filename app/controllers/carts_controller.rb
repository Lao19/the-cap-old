class CartsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_cart, only: [:show, :update, :destroy]

  def show
    @cart_items = @cart.cart_items.includes(:product)
  end

  def update
    if @cart.update(cart_params)
      redirect_to cart_path, notice: 'Cart was successfully updated.'
    else
      render :show, status: :unprocessable_entity
    end
  end

  def destroy
    @cart.cart_items.destroy_all
    redirect_to cart_path, notice: 'Cart was successfully cleared.'
  end

  private

  def set_cart
    @cart = current_user.cart || current_user.create_cart
  end

  def cart_params
    params.require(:cart).permit(:notes)
  end
end 