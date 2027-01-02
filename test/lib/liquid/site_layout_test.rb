# frozen_string_literal: true

require "test_helper"

# The .liquid views, such as the layout that each site can change
class Liquid::SiteLayoutTest < ActionView::TestCase
  def render_layout(source)
    view.render(inline: source, type: :liquid)
  end

  def test_locale
    assert_equal %(<html lang="en">), render_layout(%(<html lang="{% i18n_locale %}">))
  end

  def test_content_of_the_page
    view.content_for(:layout, "<p>Page</p>".html_safe)

    assert_equal "<main><p>Page</p></main>", render_layout("<main>{{ content_for_layout }}</main>")
  end

  def test_content_of_the_content_block_goes_before_the_layout
    view.content_for(:layout, "Layout")
    view.content_for(:content, "Block")

    assert_equal "Block", render_layout("{{ content_for_layout }}")
  end

  def test_yield
    view.content_for(:body_attributes, 'data-page="home"'.html_safe)

    assert_equal '<body data-page="home">', render_layout("<body {% yield body_attributes %}>")
    assert_equal "[]", render_layout("[{% yield other_name %}]")
  end

  def test_render_partial
    flash[:notice] = "Saved"

    assert_includes render_layout("{% render_partial 'user/shared/flash_messages' %}"), "Saved"
  end

  def test_variables_of_the_view_and_locals
    view.assign("title" => "Madrid")

    assert_equal "Madrid", render_layout("{{ title }}")
    assert_equal "es", view.render(inline: "{{ current_locale }}", type: :liquid, locals: { current_locale: :es })
  end

  def test_helpers_of_rails
    {
      "{{ 'Home' | link_to: '/' }}" => %(<a href="/">Home</a>),
      "{{ 'a@example.com' | mail_to: 'Email' }}" => %(<a href="mailto:a@example.com">Email</a>),
      "{{ 'https://example.com/a.png' | image_tag }}" => %(<img src="https://example.com/a.png" />),
      "{{ 'https://example.com/a.css' | stylesheet_path }}" => "https://example.com/a.css",
      "{{ 1234567 | number_with_delimiter }}" => "1,234,567",
      "{{ '<b>Home</b>' | strip_tags }}" => "Home"
    }.each do |source, result|
      assert_equal result, render_layout(source), source
    end
  end

  def test_an_error_in_the_template_is_raised_out_of_production
    assert_raises(ActionView::Template::Error) { render_layout("{{ 5 | divided_by: 0 }}") }
  end
end
