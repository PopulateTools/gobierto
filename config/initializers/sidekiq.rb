# frozen_string_literal: true

require "redis_configuration"
require "sidekiq/web"

redis_sidekiq_params = RedisConfiguration.new(:sidekiq).dump

Sidekiq.logger.level = Rails.logger.level

Sidekiq.configure_server do |config|
  config.redis = redis_sidekiq_params
end

Sidekiq.configure_client do |config|
  config.redis = redis_sidekiq_params
end

# Without credentials configured nobody gets in: a blank user is not nil
Sidekiq::Web.configure do |config|
  config.use(Rack::Auth::Basic) do |user, password|
    [user, password] == [
      ENV["SIDEKIQ_WEB_USR"].presence,
      ENV["SIDEKIQ_WEB_PWD"].presence
    ]
  end
end
