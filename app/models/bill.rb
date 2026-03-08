class Bill < ApplicationRecord
  has_many :bill_items, dependent: :destroy

  validates :total_amount, numericality: { greater_than_or_equal_to: 0 }
end
