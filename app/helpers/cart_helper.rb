module CartHelper
  def cart_product_count
    return 0 unless user_signed_in?
    current_user.cart&.cart_items&.count || 0
  end
end 