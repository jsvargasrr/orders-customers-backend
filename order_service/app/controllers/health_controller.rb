class HealthController < ApplicationController
  # Health checks are public, no authentication required

  # GET /health
  def check
    checks = {
      status: 'ok',
      timestamp: Time.current.iso8601,
      database: database_check,
      rabbitmq: rabbitmq_check,
      redis: redis_check
    }

    overall_status = checks.values.all? { |v| v == 'ok' } ? 'healthy' : 'unhealthy'

    render json: {
      status: overall_status,
      checks: checks
    }, status: overall_status == 'healthy' ? :ok : :service_unavailable
  end

  # GET /ready
  def ready
    if database_check == 'ok'
      render json: { status: 'ready' }, status: :ok
    else
      render json: { status: 'not ready' }, status: :service_unavailable
    end
  end

  private

  def database_check
    ActiveRecord::Base.connection.execute('SELECT 1')
    'ok'
  rescue StandardError => e
    Rails.logger.error("Database check failed: #{e.message}")
    'error'
  end

  def rabbitmq_check
    # TODO: Implement RabbitMQ health check
    'ok'
  end

  def redis_check
    Redis.current.ping == 'PONG' ? 'ok' : 'error'
  rescue StandardError => e
    Rails.logger.error("Redis check failed: #{e.message}")
    'error'
  end
end
