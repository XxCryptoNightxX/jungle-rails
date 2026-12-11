class Order < ApplicationRecord
  class InventoryUnavailable < StandardError; end

  belongs_to :user
  has_many :line_items, dependent: :destroy

  def payment_label
    { "demo" => "Demo order", "pending" => "Awaiting Stripe test payment",
      "test_paid" => "Stripe test order paid", "expired" => "Stripe test order cancelled or expired" }.fetch(payment_state)
  end

  def self.place!(user, cart, token, payment_state: "demo")
    existing = user.orders.find_by(checkout_token: token)
    return existing if existing

    transaction do
      order = user.orders.create!(email: user.email, total_cents: 0, checkout_token: token,
                                  payment_state: payment_state)
      total = 0
      cart.sort.each do |id, quantity|
        products = Product.available.where(id: id).where("quantity >= ?", quantity)
        unless products.update_all(["quantity = quantity - ?, updated_at = ?", quantity, Time.current]) == 1
          raise InventoryUnavailable, "An item in your cart is unavailable. Update your cart and try again."
        end

        product = Product.find(id)
        subtotal = product.price_cents * quantity
        order.line_items.create!(product: product, quantity: quantity,
                                 item_price_cents: product.price_cents, total_price_cents: subtotal)
        total += subtotal
      end
      order.update!(total_cents: total)
      order
    end
  rescue ActiveRecord::RecordNotUnique
    user.orders.find_by!(checkout_token: token)
  end

  def apply_checkout!(checkout)
    with_lock do
      return unless payment_state == "pending"
      return unless checkout.livemode == false && checkout.mode == "payment" &&
        checkout.metadata&.checkout_token == checkout_token && checkout.client_reference_id == id.to_s &&
        checkout.amount_total == total_cents && checkout.currency == "cad" &&
        (stripe_session_id.nil? || stripe_session_id == checkout.id)

      paid = checkout.payment_status == "paid" ||
        (total_cents.zero? && checkout.payment_status == "no_payment_required")
      if paid && checkout.status == "complete"
        update!(payment_state: "test_paid", stripe_session_id: checkout.id)
      elsif checkout.status == "expired"
        line_items.order(:product_id).each do |item|
          Product.where(id: item.product_id).update_all(["quantity = quantity + ?, updated_at = ?", item.quantity, Time.current])
        end
        update!(payment_state: "expired", stripe_session_id: checkout.id)
      end
    end
  end
end
