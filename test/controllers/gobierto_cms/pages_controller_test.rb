# frozen_string_literal: true

require "test_helper"

class GobiertoCms::PagesControllerTest < GobiertoControllerTest
  attr_reader :site, :page, :sibling_page

  def setup
    super
    @site = sites(:madrid)
    @page = gobierto_cms_pages(:privacy)
    @sibling_page = gobierto_cms_pages(:consultation_faq)
    @perform_caching = ActionController::Base.perform_caching
    ActionController::Base.perform_caching = true
    Rails.cache.clear
  end

  def teardown
    ActionController::Base.perform_caching = @perform_caching
    Rails.cache.clear
    super
  end

  def test_cached_side_navigation_uses_the_current_locale
    with_current_site(site) do
      assert_includes side_navigation(:es), sibling_page.title_translations["es"]

      english_navigation = side_navigation(:en)

      assert_includes english_navigation, sibling_page.title_translations["en"]
      assert_not_includes english_navigation, sibling_page.title_translations["es"]
    end
  end

  private

  def side_navigation(locale)
    get gobierto_cms_page_path(page.slug, locale: locale)
    assert_response :success

    response.body[%r{<menu class="side_navigation">.*?</menu>}m]
  end
end
