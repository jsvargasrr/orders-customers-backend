class HealthController < ApplicationController
  skip_before_action :authenticate_request, raise: false

  def check
    checks = {
      status: 'ok',
      timestamp: Time.current.iso8601,
      database: database_check,
      rabbitmq: rabbitmq_check
    }

    overall_status = checks.values.all? { |v| v == 'ok' } ? 'healthy' : 'unhealthy'

    render json: {
      status: overall_status,
      checks: checks
    }, status: overall_status == 'healthy' ? :ok : :service_unavailable
  end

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
    'ok' # TODO: Implement RabbitMQ health check
  end
end
