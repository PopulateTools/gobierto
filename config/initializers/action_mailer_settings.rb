# frozen_string_literal: true

if ENV["MAILER_DELIVERY_METHOD"] == "ses"
  Rails.application.config.action_mailer.delivery_method = :ses
  Rails.application.config.action_mailer.ses_settings = {
    access_key_id: ENV.fetch("AWS_ACCESS_KEY_ID") { "" },
    secret_access_key: ENV.fetch("AWS_SECRET_ACCESS_KEY") { "" },
    region: "eu-west-1"
  }

elsif ENV["MAILER_DELIVERY_METHOD"] == "smtp"
  Rails.application.config.action_mailer.delivery_method = :smtp
  Rails.application.config.action_mailer.smtp_settings = {
    address: ENV["MAILER_SMTP_ADDRESS"].presence,
    user_name: ENV["MAILER_SMTP_USER_NAME"].presence,
    password: ENV["MAILER_SMTP_PASSWORD"].presence,
    port: ENV["MAILER_SMTP_PORT"].presence&.to_i,
    authentication: ENV["MAILER_SMTP_AUTHENTICATION"].presence,
    enable_starttls_auto: ActiveModel::Type::Boolean.new.cast(ENV["MAILER_SMTP_ENABLE_STARTTLS_AUTO"] || false),
    domain: ENV["MAILER_SMTP_DOMAIN"].presence,
    openssl_verify_mode: ENV["MAILER_SMTP_OPENSSL_VERIFY_MODE"].presence
  }.compact

elsif ENV["MAILER_DELIVERY_METHOD"] == "webservice"
  Rails.application.config.action_mailer.delivery_method = :webservice
  # The delivery class should be configured in an engine
end
