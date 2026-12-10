module Admin
  class CategoriesController < BaseController
    def index
      @categories = Category.order(:name)
      @new_category = Category.new
    end

    def create
      @new_category = Category.new(category_params)
      if @new_category.save
        redirect_to admin_categories_path, notice: "Category added."
      else
        @categories = Category.order(:name)
        render :index, status: :unprocessable_content
      end
    end

    def update
      category = Category.find(params[:id])
      if category.update(category_params)
        redirect_to admin_categories_path, notice: "Category updated."
      else
        redirect_to admin_categories_path, alert: category.errors.full_messages.to_sentence
      end
    end

    private

    def category_params
      params.expect(category: [:name])
    end
  end
end
