# frozen_string_literal: true

namespace :i18n do
  namespace :js do
    desc "Export the translations for the JavaScript code"
    task export: :environment do
      I18nJS.call(config_file: Rails.root.join("config/i18n-js.yml"))
    end
  end
end
