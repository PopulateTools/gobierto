# frozen_string_literal: true

require "test_helper"

class SecretAttributeTest < ActiveSupport::TestCase
  def test_a_secret_can_be_decrypted
    assert_equal "contraseña", SecretAttribute.decrypt(SecretAttribute.encrypt("contraseña"))
  end

  # The passwords of the calendars saved before the Rails 7.1 defaults were
  # serialized with Marshal.
  def test_a_secret_serialized_with_marshal_can_be_decrypted
    key = Rails.application.secret_key_base[0..31]
    secret = ActiveSupport::MessageEncryptor.new(key, serializer: Marshal).encrypt_and_sign("contraseña")

    assert_equal "contraseña", SecretAttribute.decrypt(secret)
  end
end
