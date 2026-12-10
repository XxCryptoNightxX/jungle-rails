# Jungle

A Lighthouse Labs Rails storefront with a product catalog, category filters, persistent orders and inventory, and an administrator dashboard. Checkout records a demo order and never requests card details.

## Run locally

Use Ruby 3.4 or newer and Bundler. On Windows, install RubyInstaller with Devkit so Bundler can build native extensions.

```sh
bundle install
ruby bin/rails db:prepare
ruby bin/rails server -u webrick -b 127.0.0.1 -p 3005
```

Open [Jungle](http://127.0.0.1:3005/). Browse the seeded catalog, add products to your cart, and create an account to place a demo order. The order history and receipts are private to the account. SQLite data lives in `storage/`.

## Administrator

Set `JUNGLE_ADMIN_EMAIL` and `JUNGLE_ADMIN_PASSWORD` in your local terminal, then run `ruby bin/rails db:seed`. Use a password of at least 12 characters. If the email already exists, this command promotes that account and updates its password. Clear the variables afterward. Sign in with that account and open **Admin** to manage categories, prices, product availability, and stock.

## Tests

```sh
ruby bin/rails test
```

The integration suite covers browsing, authentication, demo checkout, duplicate submissions, inventory rollback, private receipts, and administrator access.
