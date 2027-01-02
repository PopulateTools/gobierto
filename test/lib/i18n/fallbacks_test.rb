# frozen_string_literal: true

require "test_helper"

class I18n::FallbacksTest < ActiveSupport::TestCase
  def test_fallbacks_of_each_locale
    assert_equal [:ca, :es], I18n.fallbacks[:ca]
    assert_equal [:es, :ca], I18n.fallbacks[:es]
    assert_equal [:en, :es, :ca], I18n.fallbacks[:en]
  end

  def test_translated_attribute_without_the_current_locale
    event = GobiertoCalendars::Event.new(title_translations: { "es" => "Pleno" })

    I18n.with_locale(:en) { assert_equal "Pleno", event.title }
  end
end
