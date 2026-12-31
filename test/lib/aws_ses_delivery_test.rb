# frozen_string_literal: true

require "test_helper"

class AwsSesDeliveryTest < ActiveSupport::TestCase
  SES_URL = "https://email.eu-west-1.amazonaws.com/"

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

  def ses
    @ses ||= AWS::SES::Base.new(
      access_key_id: "access_key_id",
      secret_access_key: "secret_access_key",
      server: "email.eu-west-1.amazonaws.com",
      region: "eu-west-1",
      signature_version: 4
    )
  end

  def email
    @email ||= Mail.new(
      from: "sender@example.com",
      to: "recipient@example.com",
      subject: "Subject",
      body: "Body"
    )
  end

  def stub_ses(status, body)
    @responses_served = 0
    stub_request(:post, SES_URL).to_return do |request|
      @responses_served += 1
      @request_headers = request.headers
      { status: status, body: body, headers: { "Content-Type" => "text/xml" } }
    end
  end

  # An error after the request makes Sidekiq send the same email again
  def test_an_email_accepted_by_ses_does_not_raise
    stub_ses(200, SENT_RESPONSE)

    ses.deliver!(email)

    assert_equal "0102019b-1111-2222-3333-444444444444-000000", email.message_id.split("@").first
    assert_equal 1, @responses_served
  end

  # Without it SES answers 404 and does not send the email
  def test_the_request_declares_the_content_type_of_the_form
    stub_ses(200, SENT_RESPONSE)

    ses.deliver!(email)

    assert_equal "application/x-www-form-urlencoded", @request_headers["Content-Type"]
    assert_includes @request_headers["Authorization"], "SignedHeaders=content-type;host;x-amz-date"
  end

  def test_an_email_rejected_by_ses_raises_the_error_of_the_response
    stub_ses(400, ERROR_RESPONSE)

    error = assert_raises(AWS::SES::ResponseError) { ses.deliver!(email) }

    assert_equal 400, error.code
    assert_equal "MessageRejected - Email address is not verified.", error.message
  end
end
