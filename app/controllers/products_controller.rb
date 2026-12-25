class ProductsController < ApplicationController
  SORTS = {
    "name" => { name: :asc, id: :asc },
    "low" => { price_cents: :asc, name: :asc, id: :asc },
    "high" => { price_cents: :desc, name: :asc, id: :asc }
  }.freeze

  def index
    @categories = Category.order(:name)
    @category = @categories.find(params[:category]) if params[:category].present?
    @query = params[:q].is_a?(String) ? params[:q].strip[0, 120] : ""
    @sort = SORTS.key?(params[:sort]) ? params[:sort] : "name"
    @products = (@category ? @category.products : Product.all).available
    if @query.present?
      pattern = "%#{Product.sanitize_sql_like(@query.downcase, '!')}%"
      @products = @products.where("LOWER(products.name) LIKE ? ESCAPE '!'", pattern)
    end
    @products = @products.order(SORTS.fetch(@sort))
  end

  def show
    @product = Product.available.find(params[:id])
  end

  def image
    name = params[:image]
    return head :not_found unless Product::IMAGE_NAME.match?(name)

    path = Rails.root.join("db", "seed_assets", name)
    return head :not_found unless path.file?

    send_file path, type: name.end_with?(".png") ? "image/png" : "image/jpeg", disposition: "inline"
  end
end
