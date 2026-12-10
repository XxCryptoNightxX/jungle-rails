module Admin
  class DashboardController < BaseController
    def show
      @product_count = Product.available.count
      @category_count = Category.count
      @order_count = Order.count
    end
  end
end
