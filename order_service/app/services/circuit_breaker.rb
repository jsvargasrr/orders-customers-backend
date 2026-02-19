class CircuitBreaker
  FAILURE_THRESHOLD = 5
  TIMEOUT = 60 # seconds

  def initialize
    @failure_count = 0
    @last_failure_time = nil
    @state = :closed # :closed, :open, :half_open
  end

  def call_allowed?
    case @state
    when :closed
      true
    when :open
      check_timeout
    when :half_open
      true
    end
  end

  def record_success
    @failure_count = 0
    @state = :closed
  end

  def record_failure
    @failure_count += 1
    @last_failure_time = Time.current

    if @failure_count >= FAILURE_THRESHOLD
      @state = :open
      Rails.logger.warn("Circuit breaker opened after #{@failure_count} failures")
    end
  end

  private

  def check_timeout
    return false unless @last_failure_time

    if Time.current - @last_failure_time >= TIMEOUT
      @state = :half_open
      Rails.logger.info("Circuit breaker entering half-open state")
      return true
    end

    false
  end
end
