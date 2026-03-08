class CategoriesController < ApplicationController
  def index
    @category = Category.new
    @categories = Category.includes(:items).order(:name)
  end

  def create
    @category = Category.new(category_params)
    if @category.save
      redirect_to categories_path, notice: "Category added successfully."
    else
      @categories = Category.includes(:items).order(:name)
      render :index, status: :unprocessable_entity
    end
  end

  private

  def category_params
    params.require(:category).permit(:name)
  end
end
