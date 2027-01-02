# frozen_string_literal: true

module Liquid
  module Rails
    module Filters
      module MiscFilter
        def index(list, position)
          list.at(position) if list.respond_to?(:at)
        end

        def random(input)
          rand(input.to_i)
        end

        def jsonify(input)
          JSON.dump(input)
        end

        def toggle_class_name(class_name, condition)
          class_name if condition
        end
      end
    end
  end
end

Liquid::Environment.default.register_filter(Liquid::Rails::Filters::MiscFilter)
