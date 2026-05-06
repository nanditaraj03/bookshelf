# config/initializers/redis.rb
#
# Creates a thread-safe Redis connection pool available app-wide as $redis.
# Usage anywhere in the app:
#   $redis.with { |conn| conn.get("key") }
#
require 'connection_pool'
require 'redis'

REDIS_CONFIG = {
  url: ENV.fetch("REDIS_URL") { "redis://localhost:6379/0" },
  timeout: 5
}.freeze

$redis = ConnectionPool.new(size: 5, timeout: 5) do
  Redis.new(REDIS_CONFIG)
end



Rails.logger.info "[Redis] Connection pool initialized → #{REDIS_CONFIG[:url]}"