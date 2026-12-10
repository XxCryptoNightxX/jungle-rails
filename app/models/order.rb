class Order < ApplicationRecord
  class InventoryUnavailable < StandardError; end

  belongs_to :user
  has_many :line_items, dependent: :destroy

  def self.place!(user, cart, token)
    existing = user.orders.find_by(checkout_token: token)
    return existing if existing

    transaction do
      order = user.orders.create!(email: user.email, total_cents: 0, checkout_token: token)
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
end
