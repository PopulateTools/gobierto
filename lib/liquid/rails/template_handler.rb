# frozen_string_literal: true

module Liquid
  module Rails
    # Renders the .liquid views, such as the layout of the sites
    class TemplateHandler
      def self.call(_template, source)
        "Liquid::Rails::TemplateHandler.new(self).render(#{source.inspect}, local_assigns)"
      end

      def initialize(view)
        @view = view
        @controller = view.controller
      end

      def render(source, local_assigns = {})
        template = Liquid::Template.parse(source)
        template.send(render_method, assigns(local_assigns), filters: [@controller._helpers], registers: registers).html_safe
      end

      private

      # If there's content for content block render it first, otherwise, render the layout
      def assigns(local_assigns)
        content_name = [:content, :layout].find { |name| @view.content_for?(name) }
        content = content_name ? { "content_for_layout" => @view.content_for(content_name) } : {}

        @view.assigns.merge(content, local_assigns.stringify_keys)
      end

      def registers
        { view: @view, controller: @controller }
      end

      # The errors of a template only stop the page in development and test
      def render_method
        ::Rails.env.local? ? :render! : :render
      end
    end
  end
end

ActionView::Template.register_template_handler(:liquid, Liquid::Rails::TemplateHandler)
