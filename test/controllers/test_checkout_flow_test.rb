require "test_helper"
require "minitest/mock"

class TestCheckoutFlowTest < ActionDispatch::IntegrationTest
  setup do
    @saved_env = ENV.values_at("STRIPE_SECRET_KEY", "STRIPE_WEBHOOK_SECRET")
    ENV["STRIPE_SECRET_KEY"] = "sk_test_local_only"
    ENV["STRIPE_WEBHOOK_SECRET"] = "whsec_local_only"
    category = Category.create!(name: "Test items")
    @product = category.products.create!(name: "Fern", description: "Indoor fern", quantity: 2, price_cents: 1900)
    post account_path, params: { user: { email: "payment-check@example.test", password: "a long test password" } }
    post add_item_cart_path, params: { product_id: @product.id }
    post orders_path
    @order = User.find_by!(email: "payment-check@example.test").orders.last
  end

  teardown do
    ENV["STRIPE_SECRET_KEY"], ENV["STRIPE_WEBHOOK_SECRET"] = @saved_env
  end

  test "reserves stock and redirects to test checkout; signed completion records one payment" do
    assert_respond_to TestCheckout.send(:client), :create
    assert_redirected_to order_path(@order)
    assert_equal "pending", @order.payment_state
    assert_equal 1, @product.reload.quantity
    checkout = Stripe::StripeObject.construct_from(checkout_payload(status: "open", payment_status: "unpaid"))
    TestCheckout.stub(:start, checkout) do
      post order_test_checkout_path(@order)
    end
    assert_redirected_to "https://checkout.stripe.com/c/pay/cs_test_example"

    checkout_completed = { type: "checkout.session.completed", livemode: false,
                           data: { object: checkout_payload(status: "complete", payment_status: "paid") } }
    post "/stripe/webhook", params: checkout_completed.to_json,
         headers: { "Content-Type" => "application/json", "Stripe-Signature" => "invalid" }
    assert_response :bad_request
    assert_equal "pending", @order.reload.payment_state
    post_signed_event(**checkout_completed)
    assert_response :ok
    assert_equal "test_paid", @order.reload.payment_state
    post_signed_event(**checkout_completed)
    assert_response :ok
    assert_equal 1, @product.reload.quantity
  end

  test "expiry releases the stock exactly once" do
    twice = { type: "checkout.session.expired", livemode: false,
              data: { object: checkout_payload(status: "expired", payment_status: "unpaid") } }
    2.times do
      post_signed_event(**twice)
      assert_response :ok
    end
    assert_equal "expired", @order.reload.payment_state
    assert_equal 2, @product.reload.quantity
  end

  test "live mode or an incorrect amount cannot complete the order" do
    [checkout_payload(status: "complete", payment_status: "paid", amount_total: 1),
     checkout_payload(status: "complete", payment_status: "paid", livemode: true)].each do |payload|
      post_signed_event(type: "checkout.session.completed", livemode: false, data: { object: payload })
      assert_response :ok
      assert_equal "pending", @order.reload.payment_state
    end
  end

  private

  def checkout_payload(**options)
    { id: "cs_test_example", object: "checkout.session", url: "https://checkout.stripe.com/c/pay/cs_test_example",
      mode: "payment", livemode: false, amount_total: 1900, currency: "cad",
      client_reference_id: @order.id.to_s, metadata: { checkout_token: @order.checkout_token } }.merge(options)
  end

  def post_signed_event(**event)
    body = event.to_json
    time = Time.now.to_i
    signature = OpenSSL::HMAC.hexdigest("SHA256", ENV.fetch("STRIPE_WEBHOOK_SECRET"), "#{time}.#{body}")
    post "/stripe/webhook", params: body, headers: {
      "Content-Type" => "application/json", "Stripe-Signature" => "t=#{time},v1=#{signature}"
    }
  end
end
