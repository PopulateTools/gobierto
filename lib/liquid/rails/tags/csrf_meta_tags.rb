# frozen_string_literal: true

module Liquid
  module Rails
    module Tags
      class CsrfMetaTags < Liquid::Tag
        def render(context)
          context.registers[:view].csrf_meta_tags
        end
      end
    end
  end
end

Liquid::Environment.default.register_tag("csrf_meta_tags", Liquid::Rails::Tags::CsrfMetaTags)
