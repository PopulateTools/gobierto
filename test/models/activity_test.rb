# frozen_string_literal: true

require "test_helper"

class ActivityTest < ActiveSupport::TestCase
  def test_latest_activity_of_an_action_in_a_site_is_indexed
    index = Activity.connection.indexes(:activities).find { |i| i.columns == %w(site_id action created_at) }

    assert index
    assert_equal({ "created_at" => :desc }, index.orders)
  end
end
