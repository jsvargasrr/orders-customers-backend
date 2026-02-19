module Api
  module V1
    class FeatureFlagsController < ApplicationController
      skip_before_action :authenticate_request, raise: false

      # GET /api/v1/feature_flags
      def index
        flags = {
          graphql_enabled: FeatureFlags.enabled?(Features::GRAPHQL_ENABLED),
          websockets_enabled: FeatureFlags.enabled?(Features::WEBSOCKETS_ENABLED),
          analytics_enabled: FeatureFlags.enabled?(Features::ANALYTICS_ENABLED),
          advanced_filters: FeatureFlags.enabled?(Features::ADVANCED_FILTERS),
          export_orders: FeatureFlags.enabled?(Features::EXPORT_ORDERS),
        }

        render json: flags, status: :ok
      end
    end
  end
end
