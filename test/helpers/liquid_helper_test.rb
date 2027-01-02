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

  def test_javascript_tag
    assert_match(%r{<script type="text/javascript">.*alert\(1\);.*</script>}m, render_liquid("{% javascript_tag %}alert(1);{% endjavascript_tag %}"))
  end

  def test_filters
    {
      "{{ 'some text/here' | underscore }}" => "some_text_here",
      "{{ 'some text/here' | dasherize }}" => "some-text-here",
      "{{ '1' | rjust: 3, '0' }}" => "001",
      "{{ '1' | ljust: 3, '0' }}" => "100",
      "{{ 'a' | concat: 'b', 'c' }}" => "abc",
      "{{ 'a,b' | split: ',' | index: 1 }}" => "b",
      "{{ 'a,b' | split: ',' | jsonify }}" => %(["a","b"]),
      "{{ 'active' | toggle_class_name: true }}{{ 'hidden' | toggle_class_name: false }}" => "active",
      "{{ 'date.formats.default' | t }}" => "%Y-%m-%d",
      "{{ 'Text' | unknown_filter }}" => "Text"
    }.each do |source, result|
      assert_equal result, render_liquid(source), source
    end
  end

end
