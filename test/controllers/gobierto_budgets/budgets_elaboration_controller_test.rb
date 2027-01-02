# frozen_string_literal: true

require "test_helper"

class GobiertoBudgets::BudgetsElaborationControllerTest < GobiertoControllerTest
  def site
    @site ||= sites(:madrid)
  end

  def setup
    super
    Rails.cache.clear
  end

  def test_index_looks_up_the_last_year_with_data_once
    year = Date.current.year
    # The menu asks for the last year, which has its own cache
    GobiertoBudgetsData::GobiertoBudgets::SearchEngineConfiguration::Year.stubs(:last).returns(year - 1)
    GobiertoBudgetsData::GobiertoBudgets::SearchEngineConfiguration::Year.expects(:last_year_with_data).once.returns(year)

    with_current_site(site) do
      2.times do
        get gobierto_budgets_budgets_elaboration_path
        assert_response :success
      end
    end
  end
end
