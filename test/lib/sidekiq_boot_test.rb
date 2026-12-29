# frozen_string_literal: true

require "test_helper"
require "open3"

# Some initializers only run in the Sidekiq process, so the rest of the tests
# pass even when it cannot start.
class SidekiqBootTest < ActiveSupport::TestCase
  def test_sidekiq_loads_the_application
    output, status = Open3.capture2e("bundle", "exec", "ruby", "-e", "require 'sidekiq/cli'; require './config/environment'; puts 'loaded'", chdir: Rails.root.to_s)

    assert status.success?, output
    assert_includes output, "loaded"
  end
end
