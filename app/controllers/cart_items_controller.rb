class CartItemsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_cart
  before_action :set_cart_item, only: [ :update, :destroy ]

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
        redirect_to(request.referer || catalog_index_path, notice: "Se añadieron #{@cart_items.size} artículos exitosamente.")
      else
        redirect_to(request.referer || catalog_index_path, alert: "Ingresa por favor la cantidad de artículos que desee.")
      end
    else
      # Handle single item addition
      @cart_item = @cart.cart_items.build(cart_item_params)

      if @cart_item.save
        redirect_to(request.referer || catalog_index_path, notice: "Añadido exitosamente.")
      else
        redirect_to(request.referer || catalog_index_path, alert: "No se pudo añadir.")
      end
    end
  end

  def update
    if @cart_item.update(cart_item_params)
      redirect_to cart_path, notice: "Actualizado exitosamente."
    else
      redirect_to cart_path, alert: "No se pudo actualizar."
    end
  end

  def destroy
    @cart_item.destroy
    redirect_to cart_path, notice: "Removido del carrito exitosamente."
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
