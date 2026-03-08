class StockChecksController < ApplicationController
  def index
    @categories = Category.order(:name)
    @selected_category_id = params[:category_id].presence
    @items = Item.includes(:category).order(:name)
    if @selected_category_id.present?
      @items = @items.where(category_id: @selected_category_id)
    end
  end
end
