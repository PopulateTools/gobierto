# frozen_string_literal: true

require "test_helper"

module GobiertoDashboards
  class DashboardFormTest < ActiveSupport::TestCase
    def dashboard
      @dashboard ||= gobierto_dashboards_dashboards(:urban_planning)
    end

    def test_title_replaces_the_translation_of_the_current_locale
      form = DashboardForm.new(id: dashboard.id, site_id: dashboard.site_id, title: "Housing")

      assert_equal dashboard.title_translations.merge("en" => "Housing"), form.title_translations
    end
  end
end
