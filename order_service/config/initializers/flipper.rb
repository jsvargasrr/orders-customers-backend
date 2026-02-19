require 'flipper'
require 'flipper/adapters/active_record'

Flipper.configure do |config|
  config.adapter { Flipper::Adapters::ActiveRecord.new }
end

# Enable default features in development
if Rails.env.development?
  FeatureFlags.enable(Features::GRAPHQL_ENABLED)
  FeatureFlags.enable(Features::ANALYTICS_ENABLED)
end
