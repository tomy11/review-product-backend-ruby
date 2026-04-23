puts "Seeding database..."

# Categories
electronics = Category.find_or_create_by!(slug: "electronics") do |c|
  c.name = "Electronics"
end

clothing = Category.find_or_create_by!(slug: "clothing") do |c|
  c.name = "Clothing"
end

# Products
Product.find_or_create_by!(slug: "mechanical-keyboard-tkl") do |p|
  p.name = "Mechanical Keyboard TKL"
  p.description = "Mechanical Keyboard TKL with Cherry MX Brown switches and RGB backlight"
  p.price = 2990.00
  p.image_url = "https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600"
  p.category_id = electronics.id
end

Product.find_or_create_by!(slug: "wireless-mouse-ergonomic") do |p|
  p.name = "Wireless Mouse Ergonomic"
  p.description = "Ergonomic wireless mouse with Bluetooth 5.0 support"
  p.price = 1290.00
  p.image_url = "https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=600"
  p.category_id = electronics.id
end

puts "Done!"