# frozen_string_literal: true

require "test_helper"

class DashboardsRedirectsTest < ActionDispatch::IntegrationTest
  def test_dashboards_paths_redirect_to_visualizations
    host! sites(:madrid).domain

    %w(contratos subvenciones costes).each do |dashboard|
      get "/dashboards/#{dashboard}/resumen"

      assert_response :moved_permanently
      assert_equal "/visualizaciones/#{dashboard}/resumen", response.headers["Location"]
    end
  end
end
