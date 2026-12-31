# frozen_string_literal: true

# aws-ses memoizes the response of SES in an instance variable with the name of
# the calling method, and reads that name from the text of the backtrace. Ruby
# 3.4 changed the text ('Class#method' instead of `method'), so the name was
# empty and reading the response raised an error after the email had been sent.
module Kernel
  def __called_from__
    caller_locations(2, 1).first.base_label
  end
end

# aws-ses does not declare the content type of the form it posts. Net::HTTP added
# it until Ruby 4.0, and without it SES answers 404 and does not send the email.
# The headers are complete when they are signed, so it is added at that point.
module AwsSesFormContentType
  def gen_authorization(timestamp)
    @headers["content-type"] = "application/x-www-form-urlencoded"
    super
  end
end

AWS::SES::Base.prepend(AwsSesFormContentType)
