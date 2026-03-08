class AddCodeToItems < ActiveRecord::Migration[8.0]
  def up
    add_column :items, :code, :string

    Item.reset_column_information
    Item.find_each.with_index(1) do |item, index|
      item.update_columns(code: format("ITM%04d", index))
    end

    change_column_null :items, :code, false
    add_index :items, :code, unique: true
  end

  def down
    remove_index :items, :code
    remove_column :items, :code
  end
end
