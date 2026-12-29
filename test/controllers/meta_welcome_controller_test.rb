# frozen_string_literal: true

require "test_helper"

class MetaWelcomeControllerTest < GobiertoControllerTest
  attr_reader :site, :welcome_page

  def setup
    super
    @site = sites(:madrid)
    @welcome_page = gobierto_cms_pages(:consultation_faq)
    @perform_caching = ActionController::Base.perform_caching
    ActionController::Base.perform_caching = true
    Rails.cache.clear

    site.configuration.home_page = "GobiertoCms"
    site.configuration.home_page_item_id = welcome_page.to_global_id.to_s
    site.save!

    # Resolve the site from the host on every request, as in production, so
    # each request sees the site's current updated_at.
    host! site.domain
  end

  def teardown
    ActionController::Base.perform_caching = @perform_caching
    Rails.cache.clear
    super
  end

  def test_welcome_page_changes_reach_every_cached_locale
    get_home(:en)
    get_home(:es)

    welcome_page.update!(body_translations: { "en" => "New English body", "es" => "Nuevo cuerpo" })

    assert_includes get_home(:en), "New English body"
    assert_includes get_home(:es), "Nuevo cuerpo"
  end

  def test_new_page_in_the_collection_appears_in_the_cached_navigation
    get_home(:en)

    site.pages.create!(
      collection: welcome_page.collection,
      title_translations: { "en" => "Brand new page", "es" => "Página nueva" },
      body_translations: { "en" => "Body", "es" => "Cuerpo" },
      visibility_level: "active",
      published_on: Time.zone.now
    )

    assert_includes get_home(:en), "Brand new page"
  end

  def test_archived_page_leaves_the_cached_navigation
    privacy_page = gobierto_cms_pages(:privacy)
    assert_includes get_home(:en), privacy_page.title_translations["en"]

    privacy_page.destroy

    assert_not_includes get_home(:en), privacy_page.title_translations["en"]
  end

  def test_new_home_page_replaces_the_cached_one
    get_home(:en)

    site.configuration.home_page_item_id = gobierto_cms_pages(:privacy).to_global_id.to_s
    site.save!

    assert_includes get_home(:en), "These are the privacy terms"
  end

  def test_cached_home_page_keeps_its_title_and_description
    2.times do
      html = Nokogiri::HTML(get_home(:en))

      assert_includes html.at_css("title").text, welcome_page.title_translations["en"]
      assert_predicate html.at_css("meta[name=description]"), :present?
    end
  end

  private

  def get_home(locale)
    get root_path(locale: locale)
    assert_response :success

    response.body
  end
end
