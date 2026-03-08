require "set"

catalog = {
  "pulses" => {
    items: [
      ["Toor Dal 1kg", 168], ["Moong Dal Yellow 1kg", 150], ["Moong Split Green 1kg", 156],
      ["Urad Dal 500g", 92], ["Urad Dal Split 1kg", 166], ["Chana Dal 1kg", 122],
      ["Masoor Dal 1kg", 128], ["Kala Chana 1kg", 116], ["Kabuli Chana 1kg", 138],
      ["Rajma Red 1kg", 162], ["Rajma Chitra 1kg", 158], ["Lobia 1kg", 124],
      ["Moth Beans 1kg", 132], ["Matki 1kg", 136], ["Green Peas Dried 1kg", 142],
      ["Horse Gram 1kg", 118], ["Arhar Premium 1kg", 176]
    ]
  },
  "grains" => {
    items: [
      ["Basmati Rice 5kg", 620], ["Sona Masoori Rice 5kg", 430], ["Kolam Rice 5kg", 448],
      ["Brown Rice 5kg", 510], ["Poha Thick 1kg", 82], ["Poha Thin 1kg", 78],
      ["Suji Rava 1kg", 64], ["Maida 1kg", 56], ["Whole Wheat Atta 5kg", 248],
      ["Besan 1kg", 102], ["Jowar Flour 1kg", 88], ["Bajra Flour 1kg", 84],
      ["Ragi Flour 1kg", 92], ["Corn Flour 500g", 52], ["Dalia Broken Wheat 1kg", 74],
      ["Sabudana 1kg", 106], ["Vermicelli 500g", 46], ["Idli Rice 5kg", 396]
    ]
  },
  "masala" => {
    items: [
      ["Turmeric Powder 200g", 58], ["Red Chilli Powder 200g", 84], ["Coriander Powder 200g", 62],
      ["Cumin Seeds 200g", 76], ["Mustard Seeds 200g", 42], ["Garam Masala 100g", 64],
      ["Kitchen King Masala 100g", 66], ["Chaat Masala 100g", 60], ["Sambar Powder 200g", 72],
      ["Pav Bhaji Masala 100g", 63], ["Biryani Masala 100g", 68], ["Black Pepper Whole 100g", 86],
      ["Cardamom Green 50g", 142], ["Cloves 50g", 94], ["Cinnamon Sticks 100g", 74],
      ["Asafoetida Powder 50g", 58], ["Fenugreek Seeds 200g", 38], ["Dry Mango Powder 100g", 56]
    ]
  },
  "dry ftuits" => {
    items: [
      ["Almonds 500g", 420], ["Cashew W240 500g", 460], ["Raisins Golden 500g", 210],
      ["Raisins Black 500g", 226], ["Pistachio Salted 500g", 520], ["Walnut Kernels 500g", 498],
      ["Dates Seedless 500g", 186], ["Figs Dried 250g", 234], ["Apricot Dried 250g", 218],
      ["Anjeer Premium 500g", 482], ["Makhana Roasted 250g", 172], ["Chironji 200g", 246],
      ["Pine Nuts 100g", 258], ["Dry Coconut Slices 250g", 112], ["Peanut Giri 500g", 118]
    ]
  },
  "tejana" => {
    items: [
      ["CTC Tea 1kg", 412], ["Green Tea 250g", 168], ["Coffee Powder 200g", 196],
      ["Jaggery Powder 1kg", 72], ["Sugar 1kg", 46], ["Rock Salt 1kg", 36],
      ["Black Salt 500g", 42], ["Tamarind 500g", 88], ["Vinegar White 700ml", 56],
      ["Soy Sauce 500ml", 68], ["Tomato Ketchup 1kg", 112], ["Pickle Mango 500g", 128],
      ["Pickle Lime 500g", 124], ["Papad Udad 400g", 96], ["Roasted Seviyan 500g", 54],
      ["Instant Oats 1kg", 164]
    ]
  },
  "cosmatics" => {
    items: [
      ["Bath Soap 125g", 38], ["Shampoo Sachet Pack", 62], ["Hair Oil Coconut 500ml", 184],
      ["Toothpaste 200g", 98], ["Toothbrush Pack of 2", 52], ["Face Wash 100ml", 112],
      ["Talcum Powder 300g", 104], ["Moisturizer Cream 200ml", 168], ["Handwash Liquid 500ml", 122],
      ["Sanitizer 500ml", 142], ["Detergent Powder 1kg", 126], ["Dishwash Bar Pack", 48],
      ["Shaving Cream 100g", 94], ["Razor Pack", 118], ["Deodorant Spray 150ml", 176],
      ["Laundry Bar 250g", 34]
    ]
  }
}

total_seed_items = catalog.values.sum { |group| group[:items].size }
raise "Expected 100 seeded items, got #{total_seed_items}" unless total_seed_items == 100

stop_words = %w[
  whole split premium powder seeds seedless roasted salted sticks pack
  of and dried liquid instant red black green yellow thin thick white broken
]

extract_size = lambda do |name|
  match = name.match(/(\d+)\s*(kg|g|ml|l)\b/i)
  next nil unless match

  value = match[1].to_i
  unit = match[2].downcase
  case unit
  when "kg", "l" then value * 1000
  else value
  end
end

build_initials = lambda do |name|
  words = name.scan(/[A-Za-z]+/).reject { |word| stop_words.include?(word.downcase) }
  initials = words.first(2).map { |word| word[0] }.join.upcase
  initials = words.first(3).map { |word| word[0] }.join.upcase if initials.length < 2
  initials.presence || "IT"
end

seed_names = catalog.values.flat_map { |group| group[:items].map(&:first) }
used_codes = Set.new(Item.where.not(name: seed_names).where.not(code: nil).pluck(:code))

code_for = lambda do |name|
  base = "#{build_initials.call(name)}#{extract_size.call(name) || 1}"
  candidate = base
  suffix = 2
  while used_codes.include?(candidate)
    candidate = "#{base}#{suffix}"
    suffix += 1
  end
  used_codes << candidate
  candidate
end

catalog.each do |category_name, group|
  category = Category.find_or_create_by!(name: category_name)

  group[:items].each do |name, price|
    item = Item.find_or_initialize_by(name: name)
    code = code_for.call(name)
    item.name = name
    item.code = code
    item.price = price
    item.stock = 120 if item.new_record?
    item.category = category
    item.save!
  end
end

puts "Seed complete: #{Category.count} categories, #{Item.count} items."
