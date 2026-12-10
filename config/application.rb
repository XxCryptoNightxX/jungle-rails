require_relative "boot"
require "rails"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module Jungle
  class Application < Rails::Application
    config.load_defaults 8.1
    config.session_store :cookie_store, key: "_jungle_session", same_site: :lax
  end
end
