# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"
ENV["DISABLE_DATABASE_ENVIRONMENT_CHECK"] = "1"
ENV["HOST"] = "www.example.com"

# Before the environment, to measure the files that it loads
require "simplecov"
SimpleCov.start if ENV["CI"]

require File.expand_path("../../config/environment", __FILE__)
require "rails/test_help"
require "minitest/mock"
require "minitest/reporters"
require "spy/integration"
require "webmock/minitest"
require "support/clean_run"
require "support/common_helpers"
require "support/contexts"
require "support/drivers"
require "support/session_helpers"
require "support/site_session_helpers"
require "support/app_host_helpers"
require "support/message_delivery_helpers"
require "support/gobierto_site_constraint_helpers"
require "support/asymmetric_encryptor_helpers"
require "support/site_config_helpers"
require "support/gobierto_people/submodules_helper"
require "support/environment_helper"
require "support/rack_attack_helpers"
require "capybara/email"
require "capybara/rails"
require "capybara/minitest"
require "minitest/retry"
require "vcr"
require "mocha/minitest"
require "selenium/webdriver"

# The paths of the default locale have no prefix, so the routes have to load with
# the default locale of the application.
Rails.application.reload_routes_unless_loaded
I18n.default_locale = :en
Time.zone = "Madrid"

# The reporters alias Minitest::Test#run, so they go before the modules prepended
# to it: an alias of a prepended method would call itself forever.
Minitest::Reporters.use! [
  Minitest::Reporters::DefaultReporter.new(color: true),
  Minitest::Reporters::MeanTimeReporter.new(color: true)
]

# Writes the JUnit reports that script/ci/collect_timings reads. It goes after the
# reporters above, which replace the ones registered before them.
Minitest.load :ci

Minitest::Test.prepend(CleanRun)
Minitest::Retry.use! if ENV["RETRY_FAILING_TEST"]
Minitest::Retry.on_failure do |klass, test_name|
  Capybara.reset_session!
end

WebMock.disable_net_connect!(
  allow_localhost: true,
  allow: "elasticsearch"
)

VCR.configure do |c|
  c.cassette_library_dir = "test/vcr_cassettes"
  c.hook_into :webmock
  c.allow_http_connections_when_no_cassette = true
end

ActiveRecord::Migration.maintain_test_schema!

class ActiveSupport::TestCase
  include CommonHelpers
  include SessionHelpers
  include AppHostHelpers
  include SiteSessionHelpers
  include ActiveJob::TestHelper
  include EnvironmentHelper
  include RackAttackHelpers

  fixtures :all

  AVAILABLE_LOCALES = I18n.available_locales - [:en]

  self.use_transactional_tests = true

  def setup
    I18n.locale = I18n.default_locale
    # Thread-local: a test that sets it would leak its site into the next tests
    ::GobiertoCore::CurrentScope.current_site = nil
    Rails.cache.clear
  end

  def teardown
    mocha_teardown
  end
end

class ActionDispatch::IntegrationTest
  require "support/integration/authentication_helpers"
  require "support/integration/site_session_helpers"
  require "support/integration/matcher_helpers"
  require "support/integration/page_helpers"
  require "support/integration/admin_groups_concern"
  require "support/file_uploader_helpers"
  require "support/permission_helpers"

  include Capybara::DSL
  include Integration::AuthenticationHelpers
  include Integration::SiteSessionHelpers
  include Integration::MatcherHelpers
  include Integration::PageHelpers
  include Capybara::Email::DSL
  include FileUploaderHelpers
  include GobiertoPeople::SubmodulesHelper

  Capybara.configure do |config|
    config.javascript_driver = (ENV["INTEGRATION_TEST_DRIVER"] || :headless_chrome).to_sym
    config.default_host = "http://gobierto.test"
    config.default_max_wait_time = 10
  end

  self.use_transactional_tests = true

  def setup
    super
    $redis.flushdb
    Capybara.current_driver = Capybara.default_driver
  end

  def teardown
    Capybara.reset_session!
  end

  def javascript_driver?
    Capybara.current_driver == Capybara.javascript_driver
  end

  def default_driver?
    Capybara.current_driver == Capybara.default_driver
  end
end

class GobiertoControllerTest < ActionDispatch::IntegrationTest
  require "support/integration/request_authentication_helpers"

  include Integration::RequestAuthenticationHelpers
end
