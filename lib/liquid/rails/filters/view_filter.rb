# frozen_string_literal: true

module Liquid
  module Rails
    module Filters
      # Helpers of Rails. They need a view, so they only work in the .liquid views.
      module ViewFilter
        delegate :audio_path, :audio_tag, :audio_url, :asset_path, :asset_url,
                 :distance_of_time_in_words, :excerpt, :favicon_link_tag, :font_path, :font_url,
                 :highlight, :image_path, :image_tag, :javascript_include_tag, :javascript_path,
                 :javascript_url, :link_to, :link_to_unless_current, :mail_to, :number_to_currency,
                 :number_to_human, :number_to_human_size, :number_to_percentage, :number_to_phone,
                 :number_with_delimiter, :number_with_precision, :pluralize, :simple_format,
                 :strip_links, :strip_tags, :stylesheet_link_tag, :stylesheet_path, :stylesheet_url,
                 :time_ago_in_words, :video_path, :video_tag, :video_url, :word_wrap,
                 to: :view

        private

        def view
          @context.registers[:view]
        end
      end
    end
  end
end

Liquid::Environment.default.register_filter(Liquid::Rails::Filters::ViewFilter)
