# frozen_string_literal: true

require "test_helper"

class GobiertoBudgets::ReceiptTest < ActionDispatch::IntegrationTest
  def placed_site
    @placed_site ||= sites(:madrid)
  end

  def organization_site
    @organization_site ||= sites(:organization_wadus)
  end

  def test_greeting
    with_each_current_site(placed_site, organization_site) do |site|
      visit gobierto_budgets_receipt_path

      assert has_content?("Your contribution to #{ site.name }")
    end
  end

  def test_calculate_receipt
    save_receipt_configuration_as_text

    with(site: placed_site, js: true) do
      visit gobierto_budgets_receipt_path

      all(".receipt_dropdown select")[0].select("Vivienda 80m2 en el centro")
      all(".receipt_dropdown select")[1].select("Coche pequeño")

      assert_equal ["479 €", "376 €", "493 €"], amounts(all(".receipt_item + .receipt_dropdown ~ .receipt_calc")[0])
      assert_equal ["-28%", "24%"], variations(all(".receipt_item + .receipt_dropdown ~ .receipt_calc")[0])

      assert_equal ["737 €", "994 €", "886 €"], amounts(all(".receipt_result .receipt_calc").last)
      assert_equal ["26%", "-12%"], variations(all(".receipt_result .receipt_calc").last)
    end
  end

  def test_type_the_amounts_of_the_receipt
    save_receipt_configuration_as_text("manual_input" => true)

    with(site: placed_site, js: true) do
      visit gobierto_budgets_receipt_path

      all(".toggle-clickable")[0].click
      find(".receipt_calc input").send_keys("120", :enter)
      all(".toggle-clickable")[1].click
      find(".receipt_calc input").send_keys("80", :enter)

      assert has_no_css?(".receipt_calc input")
      assert_equal ["120 €", "80 €"], all(".toggle-clickable").first(2).map(&:text)

      all(".toggle-clickable")[0].click
      assert has_css?(".receipt_calc input", count: 1)
    end
  end

  private

  # The admin form saves the configuration as JSON text, which the page parses
  def save_receipt_configuration_as_text(options = {})
    module_settings = placed_site.gobierto_budgets_settings
    configuration = module_settings.settings["budgets_receipt_configuration"].merge(options)
    module_settings.settings = module_settings.settings.merge("budgets_receipt_configuration" => configuration.to_json)
    module_settings.save!
  end

  def amounts(row)
    row.all("span").map(&:text)
  end

  def variations(row)
    row.all("small").map(&:text).grep(/%/)
  end
end
