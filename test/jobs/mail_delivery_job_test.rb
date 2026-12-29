# frozen_string_literal: true

require "test_helper"

# The rest of the tests replace deliver_later with an immediate delivery, so
# these queue the job of Action Mailer directly.
class MailDeliveryJobTest < ActiveSupport::TestCase
  def queue_mail
    ActionMailer::MailDeliveryJob.perform_later(
      "GobiertoAdmin::AdminMailer", "invitation_instructions", "deliver_now", args: [gobierto_admin_admins(:tony)]
    )
  end

  def test_queues_the_mail_when_the_transaction_is_committed
    ActiveRecord::Base.transaction do
      queue_mail

      assert_no_enqueued_jobs
    end

    assert_enqueued_jobs 1, only: ActionMailer::MailDeliveryJob
  end

  def test_does_not_queue_the_mail_when_the_transaction_is_rolled_back
    ActiveRecord::Base.transaction do
      queue_mail
      raise ActiveRecord::Rollback
    end

    assert_no_enqueued_jobs
  end
end
