# Redis configuration
if ENV['REDIS_URL'].present?
  Redis.current = Redis.new(url: ENV['REDIS_URL'])
else
  Redis.current = Redis.new(host: 'localhost', port: 6379, db: 0)
end
