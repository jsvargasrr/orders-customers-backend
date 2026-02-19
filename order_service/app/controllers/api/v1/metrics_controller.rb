module Api
  module V1
    class MetricsController < ApplicationController
      skip_before_action :authenticate_request, raise: false

      # GET /api/v1/metrics
      def index
        metrics = {
          service: 'order_service',
          timestamp: Time.current.utc.iso8601,
          uptime: calculate_uptime,
          database: {
            connected: database_connected?,
            pool_size: ActiveRecord::Base.connection_pool.size,
            active_connections: ActiveRecord::Base.connection_pool.connections.size
          },
          redis: {
            connected: redis_connected?
          },
          rabbitmq: {
            connected: rabbitmq_connected?
          }
        }

        render json: metrics, status: :ok
      end

      private

      def calculate_uptime
        # Simple uptime calculation (in production, use proper process start time)
        'N/A'
      end

      def database_connected?
        ActiveRecord::Base.connection.execute('SELECT 1')
        true
      rescue StandardError
        false
      end

      def redis_connected?
        Redis.current.ping == 'PONG'
      rescue StandardError
        false
      end

      def rabbitmq_connected?
        # TODO: Implement RabbitMQ health check
        true
      end
    end
  end
end
