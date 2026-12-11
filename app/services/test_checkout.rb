class TestCheckout
  def self.enabled?
    ENV["STRIPE_SECRET_KEY"].to_s.start_with?("sk_test_") &&
      ENV["STRIPE_WEBHOOK_SECRET"].to_s.start_with?("whsec_")
  end

  def self.start(order, receipt_url)
    checkout = client.create({
      mode: "payment",
      payment_method_types: ["card"],
      customer_email: order.email,
      client_reference_id: order.id.to_s,
      metadata: { checkout_token: order.checkout_token },
      line_items: order.line_items.includes(:product).map do |item|
        { quantity: item.quantity, price_data: {
          currency: "cad", unit_amount: item.item_price_cents,
          product_data: { name: item.product.name }
        } }
      end,
      success_url: "#{receipt_url}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: receipt_url
    }, { idempotency_key: "jungle-test-checkout-#{order.checkout_token}" })
    order.update!(stripe_session_id: checkout.id) unless order.stripe_session_id == checkout.id
    checkout
  end

  def self.retrieve(id)
    client.retrieve(id)
  end

  def self.expire(id)
    checkout = retrieve(id)
    return checkout unless checkout.status == "open"

    client.expire(id)
  end

  def self.event(payload, signature)
    Stripe::Webhook.construct_event(payload, signature, ENV.fetch("STRIPE_WEBHOOK_SECRET"))
  end

  def self.client
    Stripe::StripeClient.new(ENV.fetch("STRIPE_SECRET_KEY")).v1.checkout.sessions
  end
  private_class_method :client
end
