# frozen_string_literal: true

require "test_helper"
require "open3"

# The tests use the :test delivery method, so a change in the SES client or in
# its configuration would not break any other test.
class SesDeliveryTest < ActiveSupport::TestCase
  SEND_EMAIL = <<~'RUBY'
    require "webmock"
    WebMock.enable!
    WebMock.stub_request(:post, "https://email.eu-west-1.amazonaws.com/").to_return do |request|
      puts "content type: #{request.headers["Content-Type"]}"
      puts "action: #{URI.decode_www_form(request.body).to_h["Action"]}"
      puts "signed for: #{request.headers["Authorization"][%r{Credential=[^,]+}]}"
      { status: Integer(ENV.fetch("SES_STATUS")), body: ENV.fetch("SES_BODY"), headers: { "Content-Type" => "text/xml" } }
    end

    begin
      ActionMailer::Base.mail(from: "sender@example.com", to: "recipient@example.com", subject: "Subject", body: "Body").deliver_now
      puts "delivered"
    rescue StandardError => e
      puts "error: #{e.class} #{e.message}"
    end
  RUBY

  SENT_RESPONSE = <<~XML
    <SendRawEmailResponse xmlns="http://ses.amazonaws.com/doc/2010-12-01/">
      <SendRawEmailResult>
        <MessageId>0102019b-1111-2222-3333-444444444444-000000</MessageId>
      </SendRawEmailResult>
      <ResponseMetadata>
        <RequestId>e0abcdfa-c866-11e0-b6d0-273d09173b49</RequestId>
      </ResponseMetadata>
    </SendRawEmailResponse>
  XML

  ERROR_RESPONSE = <<~XML
    <ErrorResponse xmlns="http://ses.amazonaws.com/doc/2010-12-01/">
      <Error>
        <Type>Sender</Type>
        <Code>MessageRejected</Code>
        <Message>Email address is not verified.</Message>
      </Error>
      <RequestId>42d59b56-7407-4c4a-be0f-4c88daeea257</RequestId>
    </ErrorResponse>
  XML

  def deliver_with_ses(status:, body:)
    environment = {
      "MAILER_DELIVERY_METHOD" => "ses",
      "AWS_ACCESS_KEY_ID" => "access_key_id",
      "AWS_SECRET_ACCESS_KEY" => "secret_access_key",
      "SES_STATUS" => status.to_s,
      "SES_BODY" => body
    }

    Open3.capture2e(environment, "bundle", "exec", "rails", "runner", "-e", "test", SEND_EMAIL, chdir: Rails.root.to_s).first
  end

  def test_an_email_is_sent_with_the_configuration_of_the_application
    output = deliver_with_ses(status: 200, body: SENT_RESPONSE)

    assert_includes output, "content type: application/x-www-form-urlencoded"
    assert_includes output, "action: SendRawEmail"
    assert_match %r{signed for: Credential=access_key_id/\d+/eu-west-1/ses/aws4_request}, output
    assert_equal 1, output.scan("delivered").size, output
  end

  def test_an_email_rejected_by_ses_raises_the_reason
    output = deliver_with_ses(status: 400, body: ERROR_RESPONSE)

    assert_includes output, "MessageRejected"
    assert_includes output, "Email address is not verified."
    refute_includes output, "delivered"
  end
end
