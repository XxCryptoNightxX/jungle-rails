# Jungle

![Ruby](https://img.shields.io/badge/Ruby-A91F24?style=flat-square&logo=ruby&logoColor=white) ![Rails](https://img.shields.io/badge/Rails-B11534?style=flat-square&logo=rubyonrails&logoColor=white) ![SQLite](https://img.shields.io/badge/SQLite-165A77?style=flat-square&logo=sqlite&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=flat-square&logo=postgresql&logoColor=white) ![Stripe](https://img.shields.io/badge/Stripe-5144BD?style=flat-square&logo=stripe&logoColor=white)

Browse products by category, fill a cart, and place a demo order. The admin dashboard manages products, categories, and stock. [Lighthouse Labs course project](https://github.com/lighthouse-labs/jungle-rails#readme)

![Jungle Rails storefront with seeded products, prices, and categories](docs/project-preview.jpg)

[Run locally](#run-locally) · [Build it step by step](#build-it-step-by-step) · [Course setup](#course-setup) · [Tests](#tests)

## Run locally

Use Ruby 3.4 or newer and Bundler. On Windows, install RubyInstaller with Devkit so Bundler can build native extensions.

```sh
bundle install
ruby bin/rails db:prepare
ruby bin/rails server -u webrick -b 127.0.0.1 -p 3005
```

Open [Jungle](http://127.0.0.1:3005/). Browse the seeded catalog, add products to your cart, and create an account to place a demo order. The order history and receipts are private to the account. SQLite data lives in `storage/`.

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
