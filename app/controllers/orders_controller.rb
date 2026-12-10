class OrdersController < ApplicationController
  before_action :require_user

  def index
    @orders = current_user.orders.order(created_at: :desc)
  end

  def create
    return redirect_to cart_path, alert: "Your cart is empty." if cart.empty?

    token = session[:checkout_token] ||= SecureRandom.hex(24)
    order = Order.place!(current_user, cart, token)
    session.delete(:cart)
    session.delete(:checkout_token)
    redirect_to order_path(order), notice: "Demo order placed."
  rescue Order::InventoryUnavailable => error
    redirect_to cart_path, alert: error.message
  rescue ActiveRecord::StatementInvalid => error
    raise unless error.cause.is_a?(SQLite3::BusyException)

    redirect_to cart_path, alert: "Checkout is busy. Please try again."
  end

  def show
    @order = current_user.orders.includes(line_items: :product).find(params[:id])
  end
end
