class StructuredLogger
  class << self
    def log(level, message, context = {})
      log_data = {
        timestamp: Time.current.utc.iso8601,
        level: level.to_s.upcase,
        message: message,
        service: 'customer_service',
        **context
      }

      case level
      when :debug
        Rails.logger.debug(log_data.to_json)
      when :info
        Rails.logger.info(log_data.to_json)
      when :warn
        Rails.logger.warn(log_data.to_json)
      when :error
        Rails.logger.error(log_data.to_json)
      when :fatal
        Rails.logger.fatal(log_data.to_json)
      end
    end

    def debug(message, context = {})
      log(:debug, message, context)
    end

    def info(message, context = {})
      log(:info, message, context)
    end

    def warn(message, context = {})
      log(:warn, message, context)
    end

    def error(message, context = {})
      log(:error, message, context)
    end

    def fatal(message, context = {})
      log(:fatal, message, context)
    end
  end
end
