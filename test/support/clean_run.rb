# frozen_string_literal: true

# Minitest::Retry runs a failed test again on the same instance. Without this, the
# new attempt would find the records that the failed one memoized and changed.
module CleanRun
  def run
    test_name = name
    instance_variables.each { |variable| remove_instance_variable(variable) }
    initialize(test_name)

    super
  end
end
