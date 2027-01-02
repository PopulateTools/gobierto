# frozen_string_literal: true

require "test_helper"

class LiquidHelperTest < ActionView::TestCase

  include LiquidHelper

  def current_site
    @current_site ||= sites(:madrid)
  end

  def test_rener_liquid
    assert_equal "Wadus", render_liquid("Wadus")
    assert_equal "", render_liquid(nil)
  end

  def test_locale
    assert_equal "en", render_liquid("{% i18n_locale %}")
  end

  def test_tags_of_pages
    page = gobierto_cms_pages(:consultation_faq)

    assert_equal page.title, render_liquid("{% page_title #{page.slug} %}")
    assert_equal gobierto_cms_page_path(page.slug), render_liquid("{% page_url #{page.slug} %}")
    assert_equal "", render_liquid("{% page_url not-existing %}")
  end

  def test_filters
    {
      "{{ 'date.formats.default' | t }}" => "%Y-%m-%d",
      "{{ 'Text' | unknown_filter }}" => "Text"
    }.each do |source, result|
      assert_equal result, render_liquid(source), source
    end
  end

end
