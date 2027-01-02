# frozen_string_literal: true

# Export the translations again when they change, while the server is running
if Rails.env.development? && defined?(Rails::Server)
  Rails.application.config.after_initialize do
    require "i18n-js/listen"

    I18nJS.listen(config_file: Rails.root.join("config/i18n-js.yml"))
  end
end
