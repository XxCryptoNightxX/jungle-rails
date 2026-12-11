class TestPaymentsController < ApplicationController
  before_action :require_user
  before_action :find_pending_order

  def create
    checkout = if @order.stripe_session_id.present?
      TestCheckout.retrieve(@order.stripe_session_id)
    else
      TestCheckout.start(@order, order_url(@order))
    end

    @order.apply_checkout!(checkout)
    if checkout.status == "open" && checkout.url
      redirect_to checkout.url, allow_other_host: true
    else
      redirect_to order_path(@order)
    end
  rescue Stripe::StripeError
    redirect_to order_path(@order), alert: "Stripe test checkout is unavailable. Try again from this order."
  end

  def destroy
    checkout = if @order.stripe_session_id.present?
      TestCheckout.expire(@order.stripe_session_id)
    else
      # Start with the same idempotency key to recover a session if a prior request timed out.
      TestCheckout.expire(TestCheckout.start(@order, order_url(@order)).id)
    end
    @order.apply_checkout!(checkout)
    redirect_to order_path(@order)
  rescue Stripe::StripeError
    redirect_to order_path(@order), alert: "The Stripe session could not be closed yet. Try again."
  end

  private

  def find_pending_order
    return head :not_found unless TestCheckout.enabled?

    @order = current_user.orders.find(params[:id])
    redirect_to order_path(@order) unless @order.payment_state == "pending"
  end
end
