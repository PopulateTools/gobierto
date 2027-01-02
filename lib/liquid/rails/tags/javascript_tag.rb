# frozen_string_literal: true

module Liquid
  module Rails
    module Tags
      # {% javascript_tag %}...{% endjavascript_tag %}
      class JavascriptTag < Liquid::Block
        def render(context)
          ActionController::Base.helpers.javascript_tag(super, type: "text/javascript")
        end
      end
    end
  end
end

Liquid::Environment.default.register_tag("javascript_tag", Liquid::Rails::Tags::JavascriptTag)
