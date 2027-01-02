# frozen_string_literal: true

module Liquid
  module Rails
    module Filters
      module TextFilter
        def rjust(input, width, padding = " ")
          input.to_s.rjust(width, padding)
        end

        def ljust(input, width, padding = " ")
          input.to_s.ljust(width, padding)
        end

        def underscore(input)
          input.to_s.tr(" /", "_").underscore
        end

        def dasherize(input)
          input.to_s.tr(" /", "-").dasherize
        end

        # Joins texts, unlike the filter of Liquid with this name, which joins lists
        def concat(input, *texts)
          [input, *texts].flatten.join
        end
      end
    end
  end
end

Liquid::Environment.default.register_filter(Liquid::Rails::Filters::TextFilter)
