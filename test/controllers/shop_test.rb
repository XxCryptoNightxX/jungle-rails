require "test_helper"

class ShopTest < ActionDispatch::IntegrationTest
  PASSWORD = "test passphrase twelve"

  setup do
    @plants = Category.create!(name: "Test plants")
    @desk = Category.create!(name: "Test desk")
    @product = @plants.products.create!(name: "Fern", description: "A small fern.",
                                       image: "plante_1.jpg", quantity: 2, price_cents: 1899)
    @other = @desk.products.create!(name: "Lamp", description: "A desk lamp.",
                                   quantity: 3, price_cents: 3299)
  end

  test "the expanded catalog seeds once and serves its photos" do
    seed_path = Rails.root.join("db/seeds.rb")
    load seed_path
    collection = Product.where("image LIKE ?", "catalog-%")
    assert_equal 13, collection.count
    categories = collection.joins(:category).distinct.order("categories.name").pluck("categories.name")
    assert_equal ["Apparel", "Electronics", "Furniture", "Plants"], categories

    product = collection.find_by!(name: "Terracotta Monstera")
    product.update!(quantity: 1)
    assert_no_difference "Product.count" do
      load seed_path
    end
    assert_equal 1, product.reload.quantity

    collection.pluck(:image).each do |image|
      get catalog_image_path(image)
      assert_response :success
      assert_equal "image/jpeg", response.media_type
    end
  end

  test "browse, sign up with a cart, buy, and view a private receipt" do
    get products_path(category: @plants.id)
    assert_response :success
    assert_includes response.body, "Fern"
    assert_not_includes response.body, "Lamp"
    get catalog_image_path(@product.image)
    assert_response :success
    assert_equal "image/jpeg", response.media_type
    etag = response.headers.fetch("ETag")
    get catalog_image_path(@product.image), headers: { "If-None-Match" => etag }
    assert_response :not_modified
    assert_empty response.body

    get product_path(@product)
    assert_response :success
    assert_select "article strong", text: "$18.99 CAD"

    2.times { post add_item_cart_path, params: { product_id: @product.id } }
    post remove_item_cart_path, params: { product_id: @product.id }
    post orders_path
    assert_redirected_to new_session_path
    get new_account_path
    assert_response :success
    post account_path, params: { user: { email: "Course+Shop@example.test", password: PASSWORD } }
    assert_redirected_to root_path

    get cart_path
    assert_response :success
    assert_includes response.body, "Quantity 1"
    assert_includes response.body, "Place demo order"
    assert_difference "Order.count", 1 do
      post orders_path
    end
    customer = User.find_by!(email: "course+shop@example.test")
    order = customer.orders.last
    assert_equal 1899, order.total_cents
    assert_equal 1, @product.reload.quantity
    assert_redirected_to order_path(order)
    follow_redirect!
    assert_response :success
    assert_includes response.body, "Demo order"
    get orders_path
    assert_response :success
    assert_includes response.body, "Order ##{order.id}"
    get cart_path
    assert_includes response.body, "Your cart is empty"

    delete session_path
    User.create!(email: "another@example.test", password: PASSWORD)
    post session_path, params: { email: "another@example.test", password: PASSWORD }
    assert_redirected_to root_path
    get order_path(order)
    assert_response :not_found
  end

  test "unavailable stock rolls back all line items and leaves the cart intact" do
    post account_path, params: { user: { email: "cart@example.test", password: PASSWORD } }
    3.times { post add_item_cart_path, params: { product_id: @product.id } }
    post add_item_cart_path, params: { product_id: @other.id }
    @other.update!(quantity: 0)

    assert_no_difference ["Order.count", "LineItem.count"] do
      post orders_path
    end
    assert_redirected_to cart_path
    assert_equal 2, @product.reload.quantity
    follow_redirect!
    assert_includes response.body, "Quantity 2"
    assert_includes response.body, "Update this item before checkout"
  end

  test "checkout token makes a repeated order request idempotent" do
    user = User.create!(email: "retry@example.test", password: PASSWORD)
    selection = { @product.id.to_s => 1 }
    token = SecureRandom.hex(24)
    first = Order.place!(user, selection, token)
    assert_no_difference "Order.count" do
      assert_equal first, Order.place!(user, selection, token)
    end
    assert_equal 1, @product.reload.quantity
  end

  test "only administrators can manage products and categories" do
    User.create!(email: "admin@example.test", password: PASSWORD, admin: true)
    get admin_products_path
    assert_redirected_to root_path
    post session_path, params: { email: "admin@example.test", password: "incorrect password" }
    assert_response :unprocessable_content
    post session_path, params: { email: "admin@example.test", password: PASSWORD }
    assert_redirected_to root_path
    get admin_root_path
    assert_response :success
    post admin_categories_path, params: { category: { name: "Garden" } }
    assert_redirected_to admin_categories_path
    category = Category.find_by!(name: "Garden")
    patch admin_category_path(category), params: { category: { name: "Outdoor" } }
    assert_equal "Outdoor", category.reload.name
    get admin_categories_path
    assert_response :success
    get new_admin_product_path
    assert_response :success
    post admin_products_path, params: { product: {
      name: "Planter", description: "A pot for your plants.", quantity: 4,
      price_cents: 5500, category_id: category.id
    } }
    assert_redirected_to admin_products_path
    product = Product.find_by!(name: "Planter")
    get edit_admin_product_path(product)
    assert_response :success
    patch admin_product_path(product), params: { product: { price_cents: 5299 } }
    assert_equal 5299, product.reload.price_cents
    delete admin_product_path(product)
    assert product.reload.archived?
    get product_path(product)
    assert_response :not_found
  end
end
