# frozen_string_literal: true

require "test_helper"

class GobiertoVisualizations::VisualizationsOdssTest < ActionDispatch::IntegrationTest
  CSV_FILES = %w(odss_budgets.csv functional_budgets_odss.csv).freeze

  def setup
    super
    ::GobiertoModuleSettings.create!(
      site_id: site.id,
      module_name: "GobiertoVisualizations",
      settings: settings
    )
    CSV_FILES.each { |name| FileUtils.cp file_fixture("gobierto_visualizations/#{name}"), Rails.public_path.join("test_#{name}") }
  end

  def teardown
    CSV_FILES.each { |name| FileUtils.rm Rails.public_path.join("test_#{name}") }
    super
  end

  def site
    @site ||= sites(:madrid)
  end

  def settings
    {
      "visualizations_config" => {
        "visualizations" => {
          "odss" => {
            "enabled" => true,
            "data_urls" => {
              "odss_budgets" => "/test_odss_budgets.csv",
              "functional_budgets_odss" => "/test_functional_budgets_odss.csv"
            }
          }
        }
      }
    }
  end

  def test_budget_by_sustainable_development_goal
    with(site: site, js: true) do
      visit gobierto_visualizations_odss_summary_path(locale: "es")

      assert has_css?(".metric_box .metric", text: "9,0 M€ (90.0%)")
      assert has_css?(".metric_box .metric", text: "1,0 M€ (10.0%)")
      assert has_css?(".treemap-item-title", text: /4. Educación de calidad/i)

      rows = all(".gobierto-visualizations-table-budgets-ods-tr")
      assert_equal %w(132 231), rows.map { |row| row.first("td").text }
      assert_equal [1, 2], rows.map { |row| row.all(".ods-segment").size }
    end
  end

  def test_tooltip_of_a_budget_line
    with(site: site, js: true) do
      visit gobierto_visualizations_odss_summary_path(locale: "es")

      all(".ods-bar-container", minimum: 2).last.hover

      tooltip = find(".ods-tooltip")
      assert tooltip.has_content?("50.00%")
      assert_equal "absolute", tooltip.style("position")["position"]
    end
  end
end
