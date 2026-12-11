class ApplicationController < ActionController::Base
  helper_method :current_user, :cart, :stripe_test_checkout?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def cart
    session[:cart] ||= {}
  end

  def stripe_test_checkout?
    TestCheckout.enabled?
  end

  def require_user
    redirect_to new_session_path, alert: "Sign in to continue." unless current_user
  end

  def start_session(user)
    saved_cart = cart
    checkout_token = session[:checkout_token]
    reset_session
    session[:user_id] = user.id
    session[:cart] = saved_cart
    session[:checkout_token] = checkout_token
  end
end
