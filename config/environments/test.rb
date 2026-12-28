# frozen_string_literal: true

Rails.application.configure do
  config.secret_key_base = "074ecf44262876b32f0547beaff25b9f165719f11191392026335cef9488b3e67600ce476e3060fb57c48d5797fa9fb8e1629ea434fb09e21520cba8f1974c8e"

  # Settings specified here will take precedence over those in config/application.rb.

  config.to_prepare do
    ActiveRecord::ConnectionAdapters::PostgreSQLAdapter.create_unlogged_tables = true
  end

  # The test environment is used exclusively to run your application's
  # test suite. You never need to work with it otherwise. Remember that
  # your test database is "scratch space" for the test suite and is wiped
  # and recreated between test runs. Don't rely on the data there!
  config.cache_classes = false
  config.cache_store = :memory_store, { size: 64.megabytes }

  # Do not eager load code on boot. This avoids loading your whole application
  # just for the purpose of running a single test. If you are using a tool that
  # preloads Rails for running tests, you may have to set it to true.
  config.eager_load = false

  # Configure public file server for tests with Cache-Control for performance.
  config.public_file_server.enabled = true
  config.public_file_server.headers = {
    'Cache-Control' => "public, max-age=#{1.hour.to_i}"
  }

  # Show full error reports and disable caching.
  config.consider_all_requests_local       = true
  config.action_controller.perform_caching = false

  # Raise exceptions instead of rendering exception templates.
  config.action_dispatch.show_exceptions = :none

  # Disable request forgery protection in test environment.
  config.action_controller.allow_forgery_protection = false

  config.action_mailer.perform_caching = false

  # Tell Action Mailer not to deliver emails to the real world.
  # The :test delivery method accumulates sent emails in the
  # ActionMailer::Base.deliveries array.
  config.action_mailer.delivery_method = :test

  config.active_job.queue_adapter = :test

  # Raise on deprecation notices.
  config.active_support.deprecation = :raise

  # Raises error for missing translations
  # config.action_view.raise_on_missing_translations = true

  # Add support for HTTP OPTIONS method
  config.middleware.insert_before(0, Rack::Cors) do
    allow do
      origins "*"
      resource "*", headers: :any, methods: [:get, :post, :options]
    end
  end
end
