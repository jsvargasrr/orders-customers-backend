class CustomerCacheService
  TTL = 300 # 5 minutes

  def initialize
    @redis = Redis.new(url: ENV.fetch('REDIS_URL', 'redis://localhost:6379/0'))
  rescue StandardError => e
    Rails.logger.error("Redis connection error: #{e.message}")
    @redis = nil
  end

  def get(customer_id)
    return nil unless @redis

    cached = @redis.get(cache_key(customer_id))
    return nil unless cached

    JSON.parse(cached)
  rescue StandardError => e
    Rails.logger.error("Cache get error: #{e.message}")
    nil
  end

  def set(customer_id, customer_data)
    return false unless @redis

    @redis.setex(
      cache_key(customer_id),
      TTL,
      customer_data.to_json
    )
    true
  rescue StandardError => e
    Rails.logger.error("Cache set error: #{e.message}")
    false
  end

  def delete(customer_id)
    return false unless @redis

    @redis.del(cache_key(customer_id))
    true
  rescue StandardError => e
    Rails.logger.error("Cache delete error: #{e.message}")
    false
  end

  private

  def cache_key(customer_id)
    "customer:#{customer_id}"
  end
end
