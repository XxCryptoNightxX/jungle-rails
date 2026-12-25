# Jungle

The Rails storefront now combines category filtering with a literal, case-insensitive product-name search and name/price sorting. Search text is bound as data, LIKE wildcards are escaped, and sort clauses come only from a fixed allowlist. The separate portfolio demo keeps its existing equivalent controls.

`bundle exec rails test` includes catalog filter regressions. The explicit `review/catalog-search-sort` branch workflow prepares only the SQLite test database and blocks outbound HTTP during tests; payment-flow tests use local stubs and fixture signatures, never a payment service.

<!-- modernized-demo:start -->
## Try the modernized live demo

[**Open Jungle Rails →**](https://xxcryptonightxx.github.io/XxCryptoNightxX/jungle/) · [All eight demos](https://xxcryptonightxx.github.io/XxCryptoNightxX/) · [Demo source branch](https://github.com/XxCryptoNightxX/jungle-rails/tree/master)

A warmer storefront with a searchable catalog, product sorting, and a dedicated shopping bag.

- Browse 18 sample products; filter categories and sort by name or price.
- Adjust bag quantities with stock limits and updated totals.
- Place a demo order, view order history, and see remaining inventory change.

**Try it:** Search for “Houseplant”, add two to your bag, and place a sample order.

Checkout is a local simulation. No payment is taken, no order is sent, and no delivery is arranged.

The live edition includes the portfolio’s responsive styling and project switcher. These additions are applied by the [portfolio build](https://github.com/XxCryptoNightxX/XxCryptoNightxX/tree/main/demos); a source-only local checkout may look different. The existing setup guide below covers the source application.
<!-- modernized-screenshots:start -->
### Modernized demo screenshots

Captured from the live portfolio demo in December 2026 using sample/demo data. Click an image to open the app.

<a href="https://xxcryptonightxx.github.io/XxCryptoNightxX/jungle/"><img src="docs/modernized-demo-desktop.jpg" width="960" alt="Jungle desktop product cards, stock, prices, and shopping bag"></a>

<details>
<summary>See the mobile layout</summary>

<a href="https://xxcryptonightxx.github.io/XxCryptoNightxX/jungle/"><img src="docs/modernized-demo-mobile.jpg" width="320" alt="Jungle mobile product catalog with touch-friendly Add to cart controls"></a>

</details>
<!-- modernized-screenshots:end -->

<!-- modernized-demo:end -->

![Ruby](https://img.shields.io/badge/Ruby-A91F24?style=flat-square&logo=ruby&logoColor=white) ![Rails](https://img.shields.io/badge/Rails-B11534?style=flat-square&logo=rubyonrails&logoColor=white) ![SQLite](https://img.shields.io/badge/SQLite-165A77?style=flat-square&logo=sqlite&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=flat-square&logo=postgresql&logoColor=white) ![Stripe](https://img.shields.io/badge/Stripe-5144BD?style=flat-square&logo=stripe&logoColor=white)

Browse products by category, fill a cart, and place a demo order. The admin dashboard manages products, categories, and stock. [Lighthouse Labs course project](https://github.com/lighthouse-labs/jungle-rails#readme)

![Jungle Rails storefront with seeded products, prices, and categories](docs/project-preview.jpg)

[Run locally](#run-locally) · [Build it step by step](#build-it-step-by-step) · [Course setup](#course-setup) · [Tests](#tests)

## Case study

[![Open the live Jungle Rails demo. Filter to plants, add a houseplant, and place a demo order.](docs/jungle-walkthrough.gif)](https://xxcryptonightxx.github.io/XxCryptoNightxX/jungle/)

I extended the Rails storefront from a seed catalog into a shopping flow with categories, a cart, and order history. The browser demo checks available inventory at checkout, records the order total, and updates the remaining stock. Visitors can complete the flow without entering payment details.

## Run locally

Use Ruby 3.4 or newer and Bundler. On Windows, install RubyInstaller with Devkit so Bundler can build native extensions.

```sh
bundle install
ruby bin/rails db:prepare
ruby bin/rails server -u webrick -b 127.0.0.1 -p 3005
```

Open [Jungle](http://127.0.0.1:3005/). Browse 18 sample products across Plants, Furniture, Electronics, and Apparel. Create an account to place a demo order and view its receipt. If you already have a database, run `ruby bin/rails db:seed` to add the catalog items while keeping existing stock counts and orders. SQLite data lives in `storage/`.

## Build it step by step

1. **Trace the catalog.** Start with [routes](config/routes.rb) and follow the home page into the [products controller](app/controllers/products_controller.rb) and [product view](app/views/products/index.html.erb). Run the seed and verify a known product appears under its category.
2. **Add a cart.** Use [the cart controller](app/controllers/carts_controller.rb) and [cart view](app/views/carts/show.html.erb) to store quantities in the session. Add the same product twice, then remove it. Confirm totals and quantities change together.
3. **Add accounts and private order history.** Connect [registration](app/controllers/accounts_controller.rb) and [sign-in](app/controllers/sessions_controller.rb). Only the account that owns an order should be able to read its receipt.
4. **Make inventory follow the order.** In [the order controller](app/controllers/orders_controller.rb), recheck availability when converting the cart into line items. Snapshot the price for the receipt and keep inventory changes inside the order transaction. Attempt to buy more than the available stock and verify the order is rejected.
5. **Complete checkout.** Try the local demo checkout first. Then use [the test checkout service](app/services/test_checkout.rb) and the Stripe setup below. Verify that a signed completion updates the order and that cancellation or expiry releases its reservation.
6. **Build the admin views.** Use the [admin controllers](app/controllers/admin) to manage inventory, prices, availability, and categories. Sign in with a regular account and confirm its navigation cannot open the admin features.

> [!TIP]
> Start with one seeded product and trace it from the catalog to the receipt. Its order price should stay the same after you change the product price in Admin.

## Course setup

1. Create a PostgreSQL development database and set `JUNGLE_DATABASE_URL` to its connection URL in the shell running Rails. Run `ruby bin/rails db:prepare` to create the tables and load the catalog. To test against PostgreSQL, set `JUNGLE_TEST_DATABASE_URL` to a separate test database.
2. In a Stripe sandbox, set `STRIPE_SECRET_KEY` to a test secret key beginning with `sk_test_`. Forward Stripe’s completed and expired Checkout events with:

   ```sh
   stripe listen --events checkout.session.completed,checkout.session.expired --forward-to http://127.0.0.1:3005/stripe/webhook
   ```

3. Set `STRIPE_WEBHOOK_SECRET` to the signing secret printed by the Stripe CLI. Start Rails from the shell with both variables set.
4. Sign in, add an item, and review the order before continuing to Stripe-hosted Checkout. Use the success card shown in [Stripe’s testing instructions](https://docs.stripe.com/testing), with a future expiry and any valid-format test CVC. Return to the shop and confirm the receipt shows a paid test order. Cancelling an order or receiving a signed expiry event releases reserved inventory.

The app enables Stripe only with test credentials. Leave these variables unset for the local SQLite demo.

## Administrator

Set `JUNGLE_ADMIN_EMAIL` and `JUNGLE_ADMIN_PASSWORD` in your local terminal, then run `ruby bin/rails db:seed`. Use a password of at least 12 characters. If the email already exists, this command promotes that account and updates its password. Clear the variables afterward. Sign in with that account and open **Admin** to manage categories, prices, product availability, and stock.

## Tests

```sh
ruby bin/rails test
```

The integration suite covers browsing, authentication, demo checkout, duplicate submissions, inventory rollback, private receipts, administrator access, and signed Stripe test events.

## Product photos

The sample products are fictional. The [Unsplash License](https://unsplash.com/license) covers these illustrative photos, which are served with the storefront.

| Product | Photo credit |
| --- | --- |
| Accent chair | [Alef Morais](https://unsplash.com/photos/mid-century-armchair-and-side-table-fTOPZO66wAs/) |
| Variegated Snake Plant | [Tuccera LLC](https://unsplash.com/photos/a-potted-snake-plant-with-variegated-leaves-ZSdqbzJzgc8) |
| Terracotta Monstera | [Febri Adiawarja](https://unsplash.com/photos/monstera-plant-in-a-terracotta-pot-against-orange-wall-TSKYvXf1d4M) |
| Tabletop Succulent Garden | [Huy Phan](https://unsplash.com/photos/a-succulent-plant-with-ferns-in-a-white-pot-fkfiIdYUJDM) |
| Windowsill Planter Set | [Bonnie Kittle](https://unsplash.com/photos/assorted-potted-indoor-plants-on-table-fOZ9dh8qpVw) |
| Woven Reading Chair | [Valentin Lacoste](https://unsplash.com/photos/a-wicker-chair-with-decorative-pillows-indoors-TYkgm3OOmzE) |
| Arched Side Table | [Sebastian Morelli-Peyton](https://unsplash.com/photos/wooden-side-table-with-arched-cutout-and-plants-efhBw_BRimk) |
| Wooden Plant Stand | [Trương Tuyết Ly](https://unsplash.com/photos/wooden-stool-placed-by-a-dark-blue-wall-pD4DhKrmJ88) |
| Studio Headphones | [Sam Grozyan](https://unsplash.com/photos/black-wireless-headphones-on-white-desk-P7KF3cTRKcE) |
| Compact Desk Keyboard | [Alex de Koning](https://unsplash.com/photos/white-mechanical-keyboard-with-a-wooden-base-S7ZwwEZvTEg) |
| Portable Desk Speaker | [ERIK SETH](https://unsplash.com/photos/a-speaker-sitting-on-top-of-a-table-next-to-a-glass-soTR-_4EypI) |
| Canvas Market Tote | [JIN Qin](https://unsplash.com/photos/a-canvas-tote-bag-hangs-on-a-pole-WR4Ev2iSMt4) |
| Cloud Knit Pullover | [Yuliia Pakhomova](https://unsplash.com/photos/a-cream-colored-knitted-sweater-hanging-indoors-k8ZHLmyZvvo) |
| Ribbed Beanie | [Giulia Bertelli](https://unsplash.com/photos/gray-beanie-hat-NZ83iHvAFIk) |
