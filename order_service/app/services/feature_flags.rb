require 'flipper'

class FeatureFlags
  class << self
    def enabled?(feature_name, actor: nil)
      flipper.enabled?(feature_name, actor)
    end

    def enable(feature_name, actor: nil)
      flipper.enable(feature_name, actor)
    end

    def disable(feature_name, actor: nil)
      flipper.disable(feature_name, actor)
    end

    def enable_percentage(feature_name, percentage)
      flipper.enable_percentage_of_time(feature_name, percentage)
    end

    private

    def flipper
      @flipper ||= Flipper.new(adapter)
    end

    def adapter
      @adapter ||= Flipper::Adapters::ActiveRecord.new
    end
  end
end

# Predefined feature flags
module Features
  GRAPHQL_ENABLED = 'graphql_enabled'
  WEBSOCKETS_ENABLED = 'websockets_enabled'
  ANALYTICS_ENABLED = 'analytics_enabled'
  ADVANCED_FILTERS = 'advanced_filters'
  EXPORT_ORDERS = 'export_orders'
end
