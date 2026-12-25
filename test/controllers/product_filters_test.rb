require "test_helper"

class ProductFiltersTest < ActionDispatch::IntegrationTest
  setup do
    @plants = Category.create!(name: "Filter plants")
    @other = Category.create!(name: "Filter other")
    [["Fern mini", 999], ["Fern large", 2500], ["100% Fern_!", 1500]].each do |name, cents|
      @plants.products.create!(name: name, price_cents: cents, quantity: 1, description: "Filter fixture")
    end
    @plants.products.create!(name: "Fern archived", price_cents: 1, quantity: 1, description: "Hidden", archived: true)
    @other.products.create!(name: "Fern outside category", price_cents: 2, quantity: 1, description: "Other category")
  end

  test "combines category and case-insensitive name search with price sorting" do
    get products_path, params: { category: @plants.id, q: " fErN ", sort: "low" }
    assert_response :success
    assert_equal ["Fern mini", "100% Fern_!", "Fern large"], css_select(".grid h2 a").map(&:text)
    assert_select 'input[name="q"][value="fErN"]'
    assert_select 'select[name="category"] option[selected]', text: @plants.name
    assert_select 'select[name="sort"] option[selected]', text: "Price: low to high"
    get products_path, params: { category: @plants.id, q: "fern", sort: "high" }
    assert_equal ["Fern large", "100% Fern_!", "Fern mini"], css_select(".grid h2 a").map(&:text)
  end

  test "search metacharacters are literal and SQL-shaped input stays data" do
    ["%", "_", "!"].each do |query|
      get products_path, params: { q: query }
      assert_response :success
      assert_equal ["100% Fern_!"], css_select(".grid h2 a").map(&:text)
    end
    get products_path, params: { q: "' OR 1=1 --", sort: "price_cents DESC; DROP TABLE products" }
    assert_response :success
    assert_select ".grid h2 a", count: 0
    assert Product.exists?(name: "Fern mini")
  end

  test "unknown sort falls back to name and empty search keeps available category products" do
    get products_path, params: { category: @plants.id, q: " ", sort: "unexpected" }
    assert_response :success
    assert_equal ["100% Fern_!", "Fern large", "Fern mini"], css_select(".grid h2 a").map(&:text)
  end
end
