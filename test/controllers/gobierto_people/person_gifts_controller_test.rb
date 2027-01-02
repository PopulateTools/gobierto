# frozen_string_literal: true

require "test_helper"

class GobiertoPeople::PersonGiftsControllerTest < GobiertoControllerTest
  def site
    @site ||= sites(:madrid)
  end

  def setup
    super
    enable_submodule(site, "gifts")
    site.configuration.raw_configuration_variables = "gifts_service_url: https://gifts.example.org/madrid"
    site.save!
  end

  def test_index_redirects_to_the_gifts_service_of_the_site
    with_current_site(site) do
      get gobierto_people_gifts_path

      assert_redirected_to "https://gifts.example.org/madrid"
    end
  end
end
