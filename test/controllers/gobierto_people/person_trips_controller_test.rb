# frozen_string_literal: true

require "test_helper"

class GobiertoPeople::PersonTripsControllerTest < GobiertoControllerTest
  def site
    @site ||= sites(:madrid)
  end

  def setup
    super
    enable_submodule(site, "trips")
    site.configuration.raw_configuration_variables = "travels_service_url: https://trips.example.org/madrid"
    site.save!
  end

  def test_index_redirects_to_the_trips_service_of_the_site
    with_current_site(site) do
      get gobierto_people_trips_path

      assert_redirected_to "https://trips.example.org/madrid"
    end
  end
end
