# frozen_string_literal: true

require "test_helper"

module GobiertoCommon
  class CacheServiceTest < ActiveSupport::TestCase
    def redis_cache
      @redis_cache ||= ActiveSupport::Cache::RedisCacheStore.new(
        url: ENV.fetch("REDIS_CACHE_URL", "redis://localhost:6379/1"),
        password: ENV["REDIS_CACHE_PASSWORD"].presence
      )
    end

    def cache_service
      @cache_service ||= CacheService.new(sites(:madrid), "GobiertoCms")
    end

    def test_keys_with_redis
      Rails.stub(:cache, redis_cache) do
        cache_service.fetch("cache_service_test") { "value" }

        assert_includes cache_service.keys, cache_service.prefixed("cache_service_test")
      ensure
        cache_service.delete("cache_service_test")
      end
    end
  end
end
