# frozen_string_literal: true

require "test_helper"

class SidekiqWebTest < ActionDispatch::IntegrationTest

  def sidekiq_monitor_stats_path
    "#{sidekiq_console_path}/monitor-stats"
  end

  def auth_headers
    @auth_headers ||= {
      "Authorization" => "Basic #{Base64.encode64('sidekiq_web_usr:sidekiq_web_pwd')}"
    }
  end

  def setup
    super
    @credentials = ENV.to_h.slice("SIDEKIQ_WEB_USR", "SIDEKIQ_WEB_PWD")
    ENV["SIDEKIQ_WEB_USR"] = "sidekiq_web_usr"
    ENV["SIDEKIQ_WEB_PWD"] = "sidekiq_web_pwd"
  end

  def teardown
    ENV.delete("SIDEKIQ_WEB_USR")
    ENV.delete("SIDEKIQ_WEB_PWD")
    ENV.update(@credentials)
    super
  end

  def test_blank_credentials_are_rejected_when_none_are_configured
    ENV["SIDEKIQ_WEB_USR"] = ""
    ENV["SIDEKIQ_WEB_PWD"] = ""

    get sidekiq_console_path, headers: { "Authorization" => "Basic #{Base64.encode64(":")}" }

    assert_response 401
  end

  def test_visit_sidekiq_console
    get sidekiq_console_path

    assert_response 401

    get sidekiq_console_path, headers: auth_headers

    assert_response :success
  end

  def test_visit_sidekiq_monitor_stats
    get sidekiq_monitor_stats_path

    assert_response 401

    get sidekiq_monitor_stats_path, headers: auth_headers

    response_body = JSON.parse(response.body)

    assert_response :success
    assert response_body.has_key?("queues")
    assert response_body.has_key?("processes")
  end

end