class StocksController < ApplicationController
  def index
    @items = Item.order(:name)
  end

  def create
    @item = Item.find_by(id: params[:item_id])
    quantity = params[:quantity].to_i

    if @item.nil?
      redirect_to stocks_path, alert: "Item not found."
      return
    end

    if quantity <= 0
      redirect_to stocks_path, alert: "Stock quantity must be greater than 0."
      return
    end

    @item.update!(stock: @item.stock + quantity)
    redirect_to stocks_path, notice: "Stock updated for #{@item.name}."
  end
end
