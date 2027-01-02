# frozen_string_literal: true

module Liquid
  module GobiertoCommon
    module Tags
      class I18nLocale < Liquid::Tag
        def render(_context)
          ::I18n.locale.to_s
        end
      end
    end
  end
end

Liquid::Environment.default.register_tag("i18n_locale", Liquid::GobiertoCommon::Tags::I18nLocale)
