[
  ["Plants", "Houseplant", "An easy-care plant for a bright corner.", "plante_1.jpg", 2499, 10],
  ["Plants", "Desk plant", "Bring a little greenery to your workspace.", "plante_2.jpg", 1899, 8],
  ["Furniture", "Accent chair", "A compact chair for a quieter corner of the room.", "furniture1.jpg", 15999, 4],
  ["Electronics", "Desktop accessory", "A practical addition to your everyday setup.", "electronics1.jpg", 5999, 7],
  ["Apparel", "Everyday wear", "An easy piece to add to your daily rotation.", "apparel1.jpg", 3499, 15],
].each do |category_name, name, description, image, price, quantity|
  category = Category.find_or_create_by!(name: category_name)
  category.products.find_or_create_by!(name: name) do |product|
    product.assign_attributes(description: description, image: image, price_cents: price, quantity: quantity)
  end
end

if ENV["JUNGLE_ADMIN_EMAIL"].present? && ENV["JUNGLE_ADMIN_PASSWORD"].present?
  admin = User.find_or_initialize_by(email: ENV.fetch("JUNGLE_ADMIN_EMAIL"))
  admin.update!(admin: true, password: ENV.fetch("JUNGLE_ADMIN_PASSWORD"))
end
