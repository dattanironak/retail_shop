class HomeController < ApplicationController
  def index
    @items_count = Item.count
    @total_stock = Item.sum(:stock)
    @bills_count = Bill.count
  end
end
