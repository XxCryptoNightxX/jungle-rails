module Admin
  class ProductsController < BaseController
    before_action :find_product, only: [:edit, :update, :destroy]

    def index
      @products = Product.includes(:category).order(:archived, :name)
    end

    def new
      @product = Product.new
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Product added."
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit; end

    def update
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Product updated."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @product.update!(archived: true)
      redirect_to admin_products_path, notice: "Product archived."
    end

    private

    def find_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.expect(product: [:name, :description, :price_cents, :quantity, :category_id, :image, :archived])
    end
  end
end
