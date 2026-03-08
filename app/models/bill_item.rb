class BillItem < ApplicationRecord
  belongs_to :bill
  belongs_to :item

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, :line_total, numericality: { greater_than_or_equal_to: 0 }
end
