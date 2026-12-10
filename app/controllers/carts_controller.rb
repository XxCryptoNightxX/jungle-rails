class CartsController < ApplicationController
  def show
    @products = Product.where(id: cart.keys).index_by { |product| product.id.to_s }
  end

  def add_item
    product = Product.available.find(params[:product_id])
    quantity = cart.fetch(product.id.to_s, 0) + 1
    if quantity > product.quantity || (cart.size >= 25 && !cart.key?(product.id.to_s))
      redirect_to cart_path, alert: "Your cart has reached the limit for this item or order."
    else
      cart[product.id.to_s] = quantity
      session[:checkout_token] = SecureRandom.hex(24)
      redirect_to cart_path, notice: "Added to cart."
    end
  end

  def remove_item
    id = params[:product_id].to_s
    quantity = cart.fetch(id, 0)
    if quantity <= 1 || params[:remove_all] == "1"
      cart.delete(id)
    else
      cart[id] = quantity - 1
    end
    session[:checkout_token] = SecureRandom.hex(24)
    redirect_to cart_path
  end
end
