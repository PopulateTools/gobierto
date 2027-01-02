# frozen_string_literal: true

require "test_helper"
require "open3"

# Some initializers only run in the Sidekiq process, so the rest of the tests
# pass even when it cannot start.
class SidekiqBootTest < ActiveSupport::TestCase
  def test_sidekiq_loads_the_application
    boot = "require 'sidekiq/cli'; cli = Sidekiq::CLI.instance; cli.parse(%w[-e test]); cli.send(:boot_application); puts 'loaded'"
    output, status = Open3.capture2e("bundle", "exec", "ruby", "-e", boot, chdir: Rails.root.to_s)

    assert status.success?, output
    assert_includes output, "loaded"
  end

  # AppSignal is off in tests, and in the servers it wraps every command that
  # Sidekiq sends to Redis.
  def test_sidekiq_reads_redis_through_the_appsignal_integration
    read = <<~'RUBY'
      require "appsignal/integrations/redis_client"
      RedisClient::RubyConnection.prepend(Appsignal::Integrations::RedisClientIntegration)
      puts "redis #{Sidekiq.default_configuration.redis_info["redis_version"]}"
    RUBY
    output, status = Open3.capture2e("bundle", "exec", "rails", "runner", "-e", "test", read, chdir: Rails.root.to_s)

    assert status.success?, output
    assert_match(/^redis \d/, output)
  end
end
