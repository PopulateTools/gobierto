# frozen_string_literal: true

require "test_helper"

class BrowserCrashRecoveryTest < ActionDispatch::IntegrationTest
  def site
    @site ||= sites(:madrid)
  end

  def admin
    @admin ||= gobierto_admin_admins(:nick)
  end

  def crash_browser
    page.driver.browser.execute_cdp("Browser.crash")
  rescue Selenium::WebDriver::Error::WebDriverError
    # The browser goes away before it answers
  end

  def test_the_next_browser_test_gets_a_new_browser_after_a_crash
    with(site: site, admin: admin, js: true) do
      visit edit_admin_admin_settings_path
      crash_browser
    end

    with(site: site, admin: admin, js: true) do
      visit edit_admin_admin_settings_path

      assert_equal edit_admin_admin_settings_path, current_path
    end
  end
end
