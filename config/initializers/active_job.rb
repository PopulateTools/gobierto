# frozen_string_literal: true

if ENV["ENABLE_LOG_RAGE"].present?
  ActiveJob::Base.logger = Logger.new(IO::NULL)
end

# A mail queued inside a transaction would look for records that the transaction
# has not committed yet, and fail until the retry that comes after the commit
ActiveSupport.on_load(:action_mailer) do
  ActionMailer::MailDeliveryJob.enqueue_after_transaction_commit = :always
end
