class ProductsController < ApplicationController
  def index
    @categories = Category.order(:name)
    @category = @categories.find(params[:category]) if params[:category].present?
    @products = (@category ? @category.products : Product.all).available.order(:name)
  end

  def show
    @product = Product.available.find(params[:id])
  end

  def image
    name = params[:image]
    return head :not_found unless Product::IMAGE_NAME.match?(name)

    path = Rails.root.join("db", "seed_assets", name)
    return head :not_found unless path.file?

    file = path.stat
    return unless stale?(etag: [name, file.size, file.mtime], last_modified: file.mtime, public: true)

    send_file path, type: name.end_with?(".png") ? "image/png" : "image/jpeg", disposition: "inline"
  end
end
