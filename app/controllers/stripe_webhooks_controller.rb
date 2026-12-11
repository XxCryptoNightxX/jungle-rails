class StripeWebhooksController < ActionController::Base
  skip_forgery_protection

  def create
    return head :not_found unless TestCheckout.enabled?

    event = TestCheckout.event(request.raw_post, request.headers["Stripe-Signature"])
    if %w[checkout.session.completed checkout.session.expired].include?(event.type)
      checkout = event.data.object
      Order.find_by(id: checkout.client_reference_id)&.apply_checkout!(checkout) if event.livemode == false
    end
    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError, ArgumentError
    head :bad_request
  end
end
