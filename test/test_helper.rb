ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

if ENV["JUNGLE_TEST_NO_NETWORK"] == "1"
  require "net/http"
  Net::HTTP.prepend(Module.new do
    def connect
      raise "Outbound HTTP is disabled for isolated Rails tests"
    end
  end)
end
