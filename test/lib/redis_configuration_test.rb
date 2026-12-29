# frozen_string_literal: true

require "test_helper"

class RedisConfigurationTest < ActiveSupport::TestCase
  def test_dump_for_sidekiq
    with_environment({
      'REDIS_SIDEKIQ_PASSWORD' => 'password123',
      'REDIS_SIDEKIQ_CA_FILE' => 'path/to/cert.crt',
      'REDIS_SIDEKIQ_URL' => 'redis://localhost:6379/2'
    }) do
      @configuration = RedisConfiguration.new(:sidekiq)

      assert_equal(
        {
          url: 'redis://localhost:6379/2',
          password: 'password123',
          ssl_params: { ca_file: 'path/to/cert.crt' }
        },
        @configuration.dump
      )
    end
  end

  def test_dump_for_sidekiq_with_no_password
    with_environment({
      'REDIS_SIDEKIQ_CA_FILE' => 'path/to/cert.crt',
      'REDIS_SIDEKIQ_URL' => 'redis://localhost:6379/2'
    }) do
      @configuration = RedisConfiguration.new(:sidekiq)

      assert_equal(
        {
          url: 'redis://localhost:6379/2',
          ssl_params: { ca_file: 'path/to/cert.crt' }
        },
        @configuration.dump
      )
    end
  end

  def test_cache_survives_a_connection_closed_by_the_server
    with_environment({
      'REDIS_CACHE_URL' => ENV.fetch('REDIS_CACHE_URL', 'redis://localhost:6379/1'),
      'REDIS_CACHE_PASSWORD' => ENV['REDIS_CACHE_PASSWORD']
    }) do
      configuration = RedisConfiguration.new(:cache).dump
      # The cache keeps the 6.1 format until the defaults of Rails 7.0 are loaded
      cache = ActiveSupport.deprecator.silence { ActiveSupport::Cache::RedisCacheStore.new(namespace: 'redis_configuration_test', **configuration) }
      cache.write('key', 'value')

      connection_id = cache.redis.with { |redis| redis.call([:client, :id]) }
      Redis.new(url: configuration[:url], password: configuration[:password]).call([:client, :kill, :id, connection_id])

      assert_equal 'value', cache.read('key')
    ensure
      cache&.delete('key')
    end
  end

  def test_invalid_scope
    assert_raises(ArgumentError) do
      RedisConfiguration.new(:invalid)
    end
  end
end
