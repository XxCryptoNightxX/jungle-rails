class CategoriesController < ApplicationController
  def show
    category = Category.find(params[:id])
    redirect_to products_path(category: category.id)
  end
end
