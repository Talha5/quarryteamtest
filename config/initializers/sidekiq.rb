# Sidekiq configuration
redis_url = ENV.fetch("REDIS_URL") { "redis://localhost:6379/0" }

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end

# For ActionCable in development
if Rails.env.development?
  config.web_console.whitelisted_ips = "10.0.2.2" if defined?(config.web_console)
end
