require_relative 'boot'

require 'rails/all'

Bundler.require(*Rails.groups)

module CustomerService
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = true

    config.time_zone = 'UTC'
    config.active_record.default_timezone = :utc

    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins '*'
        resource '*',
          headers: :any,
          methods: [:get, :post, :put, :patch, :delete, :options, :head]
      end
    end

    config.log_level = ENV.fetch('LOG_LEVEL', 'info').to_sym
    config.log_formatter = ::Logger::Formatter.new
  end
end
