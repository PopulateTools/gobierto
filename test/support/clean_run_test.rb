# frozen_string_literal: true

require "test_helper"

class CleanRunTest < ActiveSupport::TestCase
  def test_every_run_starts_without_the_state_of_the_previous_one
    seen = []
    test_case = Class.new(Minitest::Test) do
      define_method(:test_memoizing) do
        seen << @memoized
        @memoized = "changed"
        flunk
      end
    end
    # Minitest would run it as one more test of the suite
    Minitest::Runnable.runnables.delete(test_case)

    # Below Minitest::Retry, which would add its own attempts
    run = CleanRun.instance_method(:run).bind(test_case.new("test_memoizing"))
    results = Array.new(2) { run.call }

    assert_equal [nil, nil], seen
    assert_equal [1, 1], results.map { |result| result.failures.size }
  end
end
