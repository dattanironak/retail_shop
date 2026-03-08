class CreateBills < ActiveRecord::Migration[8.0]
  def change
    create_table :bills do |t|
      t.decimal :total_amount, precision: 12, scale: 2, null: false, default: 0

      t.timestamps
    end
  end
end
