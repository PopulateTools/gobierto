# frozen_string_literal: true

require "test_helper"

module GobiertoPlans
  class PlanDashboardsTest < ActionDispatch::IntegrationTest
    def setup
      super
      # The header of the plan needs the names of the levels
      plan.update!(configuration_data: gobierto_plans_plans(:strategic_plan).configuration_data.to_json)
    end

    def site
      @site ||= sites(:madrid)
    end

    def plan
      @plan ||= gobierto_plans_plans(:dashboards_plan)
    end

    def dashboard
      @dashboard ||= gobierto_dashboards_dashboards(:indicators)
    end

    def dashboards_path
      gobierto_plans_plan_dashboards_path(slug: plan.plan_type.slug, year: plan.year)
    end

    def test_dashboard_shows_its_widgets
      with(site: site, js: true) do
        visit dashboards_path

        assert has_css?("h1", text: "Nulla irure minim")
        # Each widget takes half of the page
        assert has_css?(".vgl-item", count: dashboard.widgets_configuration.size) { |widget| widget.rect.width > 300 }
      end
    end
  end
end
