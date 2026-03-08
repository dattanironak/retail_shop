class BillsController < ApplicationController
  def index
    @bills = Bill.includes(bill_items: :item).order(created_at: :desc).limit(20)
  end

  def new
    @items = Item.order(:code)
  end

  def show
    @bill = Bill.includes(bill_items: :item).find(params[:id])
  end

  def create
    selected = selected_quantities
    if selected.empty?
      redirect_to new_bill_path, alert: "Please add quantity for at least one item."
      return
    end

    requested_by_id = selected.each_with_object({}) do |(item_id, qty), memo|
      memo[item_id] = memo.fetch(item_id, 0) + qty
    end

    bill = nil
    ActiveRecord::Base.transaction do
      locked_items = Item.lock.where(id: requested_by_id.keys).index_by(&:id)
      if locked_items.size != requested_by_id.size
        redirect_to new_bill_path, alert: "One or more items were not found."
        raise ActiveRecord::Rollback
      end

      insufficient = requested_by_id.find do |item_id, qty|
        locked_items[item_id].stock < qty
      end

      if insufficient.present?
        item_id, qty = insufficient
        item = locked_items[item_id]
        redirect_to new_bill_path, alert: "Insufficient stock for #{item.name}. Requested #{qty}, available #{item.stock}."
        raise ActiveRecord::Rollback
      end

      total = 0.to_d
      bill = Bill.create!(total_amount: 0)

      requested_by_id.each do |item_id, qty|
        item = locked_items[item_id]
        line_total = item.price * qty
        bill.bill_items.create!(
          item: item,
          quantity: qty,
          unit_price: item.price,
          line_total: line_total
        )
        item.update!(stock: item.stock - qty)
        total += line_total
      end

      bill.update!(total_amount: total)
    end

    return if performed?

    redirect_to bill_path(bill), notice: "Bill generated successfully."
  rescue StandardError => e
    redirect_to new_bill_path, alert: "Could not create bill: #{e.message}"
  end

  private

  def selected_quantities
    if params[:line_items].present?
      Array(params[:line_items]).each_with_object([]) do |line, list|
        item_id = line[:item_id].to_i
        qty = line[:quantity].to_i
        next unless item_id.positive? && qty.positive?

        list << [item_id, qty]
      end
    else
      quantities = params.fetch(:quantities, {})
      quantities.each_with_object([]) do |(item_id, raw_qty), list|
        qty = raw_qty.to_i
        next unless qty.positive?

        list << [item_id.to_i, qty]
      end
    end
  end
end
