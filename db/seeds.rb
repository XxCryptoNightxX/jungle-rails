[
  ["Plants", "Houseplant", "An easy-care plant for a bright corner.", "plante_1.jpg", 2499, 10],
  ["Plants", "Desk plant", "Bring a little greenery to your workspace.", "plante_2.jpg", 1899, 8],
  ["Furniture", "Accent chair", "A compact chair for a quieter corner of the room.", "furniture1.jpg", 15999, 4],
  ["Electronics", "Desktop accessory", "A practical addition to your everyday setup.", "electronics1.jpg", 5999, 7],
  ["Apparel", "Everyday wear", "An easy piece to add to your daily rotation.", "apparel1.jpg", 3499, 15],
  ["Plants", "Variegated Snake Plant",
   "Upright leaves with pale edges make a good fit for a narrow shelf. Let the soil dry before watering.",
   "catalog-snake-plant.jpg", 2999, 12],
  ["Plants", "Terracotta Monstera",
   "Broad split leaves spill over an earthy clay pot. Give it bright, indirect light and room for the next leaf to unfurl.",
   "catalog-terracotta-monstera.jpg", 4499, 7],
  ["Plants", "Tabletop Succulent Garden",
   "A small white bowl of sculptural greenery for a sunny sill. Its low profile leaves plenty of space on a coffee table.",
   "catalog-succulent-garden.jpg", 2199, 14],
  ["Plants", "Windowsill Planter Set",
   "A mix of small pots for your cuttings, kitchen herbs, and the plants you keep meaning to repot. Line them up in the window or split them between rooms.",
   "catalog-windowsill-planters.jpg", 3299, 9],
  ["Furniture", "Woven Reading Chair",
   "A woven seat with a relaxed back and room for your favourite cushion. Pull it up to a window or use it to finish a quiet corner.",
   "catalog-woven-reading-chair.jpg", 18999, 4],
  ["Furniture", "Arched Side Table",
   "A compact wooden table with an arched opening. The top has room for a lamp and a mug, with space below for your current reads.",
   "catalog-arch-side-table.jpg", 8499, 6],
  ["Furniture", "Wooden Plant Stand",
   "A sturdy, low wooden stand that gives a trailing plant room to hang. Its small footprint fits beside a sofa or at the end of a hall.",
   "catalog-wooden-plant-stand.jpg", 3999, 8],
  ["Electronics", "Studio Headphones",
   "Cushioned over-ear headphones for a focused work session or a late-night album. The understated black finish suits a tidy desktop.",
   "catalog-studio-headphones.jpg", 8999, 10],
  ["Electronics", "Compact Desk Keyboard",
   "A compact mechanical keyboard with light keys and a warm wood-tone base. The small layout frees up room for a mouse and a notebook.",
   "catalog-compact-desk-keyboard.jpg", 6499, 11],
  ["Electronics", "Portable Desk Speaker",
   "A small speaker for a podcast while you work or a playlist while you make dinner. Tuck it on a bookshelf when you want your desk clear.",
   "catalog-portable-desk-speaker.jpg", 5499, 9],
  ["Apparel", "Canvas Market Tote",
   "An everyday canvas bag for produce, library books, or a spare sweater. Fold it flat and keep it handy for unplanned stops.",
   "catalog-canvas-market-tote.jpg", 1999, 18],
  ["Apparel", "Cloud Knit Pullover",
   "A cream knit with a relaxed shape for cool mornings. Wear it over a collared shirt or keep it by the door for a late walk.",
   "catalog-cloud-knit-pullover.jpg", 5499, 7],
  ["Apparel", "Ribbed Beanie",
   "A soft grey beanie with a fold-over cuff. Slip it in a coat pocket for the first cold stretch of the commute.",
   "catalog-ribbed-beanie.jpg", 2299, 13],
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
