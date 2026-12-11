class OrdersController < ApplicationController
  before_action :require_user

  def index
    @orders = current_user.orders.order(created_at: :desc)
  end

  def create
    return redirect_to cart_path, alert: "Your cart is empty." if cart.empty?

    token = session[:checkout_token] ||= SecureRandom.hex(24)
    payment_state = TestCheckout.enabled? ? "pending" : "demo"
    order = Order.place!(current_user, cart, token, payment_state: payment_state)
    session.delete(:cart)
    session.delete(:checkout_token)
    message = order.payment_state == "pending" ? "Review your order, then continue to Stripe test checkout." : "Demo order placed."
    redirect_to order_path(order), notice: message
  rescue Order::InventoryUnavailable => error
    redirect_to cart_path, alert: error.message
  rescue ActiveRecord::StatementInvalid => error
    raise unless error.cause.is_a?(SQLite3::BusyException)

    redirect_to cart_path, alert: "Checkout is busy. Please try again."
  end

  def show
    @order = current_user.orders.includes(line_items: :product).find(params[:id])
    if TestCheckout.enabled? && @order.payment_state == "pending" && params[:session_id].present? &&
        params[:session_id] == @order.stripe_session_id
      @order.apply_checkout!(TestCheckout.retrieve(@order.stripe_session_id))
    end
  rescue Stripe::StripeError
    flash.now[:alert] = "The Stripe test payment could not be verified yet. Check your order again in a moment."
    render :show
  end
end
