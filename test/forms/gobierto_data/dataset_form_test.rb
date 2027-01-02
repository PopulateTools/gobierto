# frozen_string_literal: true

require "test_helper"

module GobiertoData
  class DatasetFormTest < ActiveSupport::TestCase
    def dataset
      @dataset ||= gobierto_data_datasets(:users_dataset)
    end

    def test_name_replaces_the_translation_of_the_current_locale
      form = DatasetForm.new(id: dataset.id, site_id: dataset.site_id, name: "Citizens")

      assert_equal dataset.name_translations.merge("en" => "Citizens"), form.name_translations
    end
  end
end
