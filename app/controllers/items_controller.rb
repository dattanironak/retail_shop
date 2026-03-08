class ItemsController < ApplicationController
  require "roo"
  require "caxlsx"

  def index
    @categories = Category.left_joins(:items).select("categories.*, COUNT(items.id) AS items_count").group("categories.id").order(:name)
    @selected_category_id = params[:category_id].presence
    @items = Item.includes(:category).order(:name)
    if @selected_category_id.present?
      @items = @items.where(category_id: @selected_category_id)
    end
  end

  def new
    @item = Item.new
    @categories = Category.order(:name)
  end

  def create
    @item = Item.new(item_params)
    if @item.save
      redirect_to items_path, notice: "Item added successfully."
    else
      @categories = Category.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @item = Item.find(params[:id])
    @categories = Category.order(:name)
  end

  def update
    @item = Item.find(params[:id])
    if @item.update(item_params)
      redirect_to items_path, notice: "Item updated successfully."
    else
      @categories = Category.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def import
    if params[:file].blank?
      redirect_to items_path, alert: "Please choose an XLSX file to import."
      return
    end

    file = params[:file]
    unless File.extname(file.original_filename).downcase == ".xlsx"
      redirect_to items_path, alert: "Only .xlsx files are supported."
      return
    end

    sheet = Roo::Spreadsheet.open(file.path, extension: :xlsx).sheet(0)
    header = sheet.row(1).map { |value| value.to_s.strip.downcase }
    expected = %w[code name category price stock]

    unless header == expected
      redirect_to items_path, alert: "Invalid template header. Expected: #{expected.join(', ')}"
      return
    end

    created = 0
    updated = 0
    errors = []

    (2..sheet.last_row).each do |row_number|
      row = sheet.row(row_number)
      code = row[0].to_s.strip.upcase
      name = row[1].to_s.strip
      category_name = row[2].to_s.strip
      price = row[3].to_d
      stock = row[4].to_i

      if code.blank? || name.blank?
        errors << "Row #{row_number}: code and name are required."
        next
      end

      category = category_name.present? ? Category.find_or_create_by(name: category_name.downcase) : nil
      item = Item.find_or_initialize_by(code: code)
      item.name = name
      item.category = category
      item.price = price
      item.stock = stock

      if item.save
        item.previously_new_record? ? created += 1 : updated += 1
      else
        errors << "Row #{row_number}: #{item.errors.full_messages.join(', ')}"
      end
    end

    message = "Import complete. Created: #{created}, Updated: #{updated}."
    message += " Errors: #{errors.first(5).join(' | ')}" if errors.any?
    redirect_to items_path, notice: message
  rescue StandardError => e
    redirect_to items_path, alert: "Import failed: #{e.message}"
  end

  def demo_template
    package = Axlsx::Package.new
    workbook = package.workbook

    workbook.add_worksheet(name: "Items") do |sheet|
      sheet.add_row %w[code name category price stock]
      sheet.add_row ["UD500", "Urad Dal 500g", "pulses", 92, 120]
      sheet.add_row ["BR5000", "Basmati Rice 5kg", "grains", 620, 80]
      sheet.add_row ["TP200", "Turmeric Powder 200g", "masala", 58, 150]
      sheet.add_row ["AL500", "Almonds 500g", "dry ftuits", 420, 60]
      sheet.add_row ["TEA1000", "CTC Tea 1kg", "tejana", 412, 50]
      sheet.add_row ["BS125", "Bath Soap 125g", "cosmatics", 38, 200]
    end

    send_data package.to_stream.read,
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
              disposition: "attachment",
              filename: "items_import_template.xlsx"
  end

  private

  def item_params
    params.require(:item).permit(:code, :name, :price, :category_id)
  end
end
