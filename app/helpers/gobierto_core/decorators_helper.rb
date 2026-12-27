# frozen_string_literal: true

module GobiertoCore
  module DecoratorsHelper
    def render_decorator_template(decorator_or_resource, template, options = {})
      decorator = decorator_or_resource.try(:decorator) || decorator_or_resource
      decorator_path = decorator.name.underscore
      template_name = decorator.try(template)
      return if template_name.blank?

      partial_path = File.join("shared/decorators", decorator_path, template_name.to_s)

      return unless lookup_context.exists?(partial_path, [], true)

      render(partial_path, options)
    end
  end
end
