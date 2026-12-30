# frozen_string_literal: true

require "test_helper"

module GobiertoData
  class DatasetMetaSerializerTest < ActiveSupport::TestCase
    def dataset
      @dataset ||= gobierto_data_datasets(:users_dataset)
    end

    def cache_key
      serializer = DatasetMetaSerializer.new(dataset, site: dataset.site)
      serializer.cache_key(ActiveModelSerializers::Adapter::Attributes.new(serializer))
    end

    def test_cache_is_not_shared_between_versions_of_rails
      current_version_key = cache_key

      Rails.stubs(:version).returns("0.0.1")

      refute_equal current_version_key, cache_key
    end
  end
end
