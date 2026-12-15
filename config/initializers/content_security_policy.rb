# frozen_string_literal: true

# Be sure to restart your server when you modify this file.

# Application-wide content security policy. More info at:
# https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Content-Security-Policy
#
# Browsers only report what the policy would block: sites load their own scripts
# through the head markup of their configuration, and the policy has to cover them
# before it is enforced.
#
# Scripts are limited to Gobierto and the third parties its pages load. Vue
# compiles templates at runtime, which needs 'unsafe-eval', and the views have
# inline scripts, which need 'unsafe-inline'.
Rails.application.config.content_security_policy do |policy|
  policy.default_src :self
  policy.base_uri :self
  policy.object_src :none
  policy.frame_ancestors :self
  policy.script_src :self,
                    :unsafe_inline,
                    :unsafe_eval,
                    "https://cdn.jsdelivr.net",
                    "https://unpkg.com",
                    "https://code.jquery.com",
                    "https://maps.googleapis.com",
                    "https://www.google-analytics.com",
                    "https://www.googletagmanager.com"
  policy.style_src :self, :unsafe_inline, :https
  policy.img_src :self, :https, :data, :blob
  policy.font_src :self, :https, :data
  policy.connect_src :self, :https
  policy.frame_src :self, :https
  policy.worker_src :self, :blob
end

Rails.application.config.content_security_policy_report_only = true
