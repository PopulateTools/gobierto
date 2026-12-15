# frozen_string_literal: true

require "test_helper"

class GobiertoBudgets::ProvidersTest < ActionDispatch::IntegrationTest
  INVOICES = {
    "Refund" => { value: -50.25, provider_name: "Acme" },
    "Free sample" => { value: 0, provider_name: "Acme" },
    "Paper" => { value: 99.99, provider_name: "Acme" },
    "Chairs" => { value: 100, provider_name: "Wadus" },
    "Tables" => { value: 150.75, provider_name: "Acme" },
    "Screens" => { value: 200, provider_name: "Wadus" },
    "Laptops" => { value: 200.5, provider_name: "Wadus" }
  }.freeze

  def setup
    super
    @path = gobierto_budgets_providers_path

    settings = site.gobierto_budgets_settings
    settings.update!(settings: settings.settings.merge("budgets_providers_enabled" => true))

    GobiertoBudgets::Data::Invoices.stubs(:dump_csv).returns(invoices_csv)
  end

  def site
    @site ||= sites(:madrid)
  end

  def test_filter_invoices_by_amount_interval
    with_invoices_table do
      filter_by_amount("100 - 200")
      assert_amount_filter "100 → 200"
      assert_invoices "Chairs", "Tables", "Screens"
    end
  end

  def test_filter_invoices_with_an_open_interval
    with_invoices_table do
      filter_by_amount("200 - ")
      assert_invoices "Screens", "Laptops"

      filter_by_amount(" - 99")
      assert_invoices "Refund", "Free sample"

      filter_by_amount(:backspace)
      assert_amount_filter " → "
      assert_invoices(*INVOICES.keys)
    end
  end

  def test_filter_invoices_by_zero_and_negative_amounts
    with_invoices_table do
      filter_by_amount("-51 - -50")
      assert_invoices "Refund"

      filter_by_amount("0 - 0")
      assert_invoices "Free sample"
    end
  end

  def test_filter_invoices_by_amount_and_provider
    with_invoices_table do
      find(".jsgrid-filter-row td:nth-child(2) input").set("wadus")
      filter_by_amount(" - 200")
      assert_invoices "Chairs", "Screens"
    end
  end

  def test_amount_filter_only_accepts_numbers_around_the_separator
    with_invoices_table do
      type_amount("1a0.0€-x200")
      assert_amount_filter "100 → 200"

      # Three delete the 200, the fourth skips the separator and the fifth deletes from the 100
      amount_filter.send_keys(*[:backspace] * 5)
      assert_amount_filter "10 → "
    end
  end

  private

  def with_invoices_table(&block)
    with(site: site, js: true) do
      visit @path

      within("#providers-table") do
        assert_invoices(*INVOICES.keys)
        block.call
      end
    end
  end

  def amount_filter
    find(".interval-input input")
  end

  def type_amount(keys)
    amount_filter.send_keys([:control, "a"], keys)
  end

  def filter_by_amount(keys)
    type_amount(keys)
    amount_filter.send_keys(:enter)
  end

  def assert_amount_filter(value)
    assert_equal value, amount_filter.value
    # The input is transparent, what the user sees is the text over it
    assert_equal value, find(".interval-input-text").native.property("textContent")
  end

  def assert_invoices(*subjects)
    assert_selector ".jsgrid-grid-body tr", count: subjects.size
    subjects.each { |subject| assert_selector ".jsgrid-grid-body td", exact_text: subject }
  end

  def invoices_csv
    CSV.generate do |csv|
      csv << %w(value date provider_id provider_name paid subject freelance)
      INVOICES.each do |subject, invoice|
        csv << [invoice[:value], 1.week.ago.to_date, "B12345678", invoice[:provider_name], true, subject, false]
      end
    end
  end
end
