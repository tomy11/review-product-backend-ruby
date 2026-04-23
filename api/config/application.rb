require_relative "boot"

require "rails/all"

Bundler.without "development:test" unless ENV["RAILS_ENV"] == "test"

require_relative "../app/helpers/application_helper"

module ProductReviewApi
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = true

    config.autoload_lib(ignore: %w[assets tmp])

    config.generators do |g|
      g.orm :active_record
      g.test_framework :test_unit, fixture: false
      g.fixture_replacement :factory_bot
    end
  end
end