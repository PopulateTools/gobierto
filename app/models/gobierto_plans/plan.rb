# frozen_string_literal: true

module GobiertoPlans
  class Plan < ApplicationRecord
    acts_as_paranoid column: :archived_at

    include ActsAsParanoidAliases
    include GobiertoCommon::Sluggable

    belongs_to :site
    belongs_to :plan_type
    belongs_to :categories_vocabulary, class_name: "GobiertoCommon::Vocabulary", foreign_key: :vocabulary_id, optional: true
    belongs_to :statuses_vocabulary, class_name: "GobiertoCommon::Vocabulary", foreign_key: :statuses_vocabulary_id, optional: true
    has_many :categories, through: :categories_vocabulary, source: :terms, class_name: "GobiertoCommon::Term"

    translates :title, :introduction, :footer

    enum :visibility_level, { draft: 0, published: 1 }

    after_restore :set_slug

    validates :site, :title, :introduction, :plan_type_id, :year, presence: true
    validates :year, uniqueness: { scope: :plan_type }
    validates :slug, uniqueness: { scope: :site_id }

    scope :sort_by_updated_at, -> { order(updated_at: :desc) }
    scope :sort_by_year, -> { order(year: :desc) }

    def configuration_data
      data = read_attribute(:configuration_data)
      JSON.parse(data) unless data.blank?
    end

    def nodes
      @nodes ||= Node.joins(categories: [:vocabulary]).where(terms: { vocabulary_id: categories_vocabulary&.id }).order(position: :asc, id: :asc)
    end

    def indicators?
      indicators.exists?
    end

    def indicators
      GobiertoCommon::CustomFieldRecord
        .includes(:custom_field)
        .where(custom_fields: { instance_id: id, field_type: :plugin })
        .where("#{GobiertoCommon::CustomField.table_name}.options @> ?", { configuration: { plugin_type: :table } }.to_json)
    end

    def levels
      categories.maximum("level") || 0
    end

    def node_size
      nodes.count
    end

    def global_progress
      nodes_for_progress.average(:progress).to_f
    end

    def nodes_for_progress
      @nodes_for_progress ||= filter_progress_countable_statuses(nodes)
    end

    def progress_excluded_nodes?
      return false if progress_countable_status_ids.blank?

      nodes_for_progress.count < node_size
    end

    def progress_excluded_statuses
      return GobiertoCommon::Term.none if progress_countable_status_ids.blank? || statuses_vocabulary.blank?

      statuses_vocabulary.terms.where.not(id: progress_countable_status_ids)
    end

    def filter_progress_countable_statuses(scope)
      return scope if progress_countable_status_ids.blank?

      scope.with_status(statuses_vocabulary.terms.where(id: progress_countable_status_ids))
    end

    def attributes_for_slug
      [title]
    end

    def vocabulary_shared_with_other_plans?
      return unless vocabulary_id

      self.class.with_deleted.where(vocabulary_id: vocabulary_id).where.not(id: id).exists?
    end

    def front_available_custom_fields
      available_custom_fields.where.not(uid: configuration_data&.fetch("fields_to_not_show_in_front", []))
    end

    def available_custom_fields
      instance_level_custom_fields.presence || site.custom_fields.where(class_name: "GobiertoPlans::Node").sorted
    end

    def instance_level_custom_fields
      ::GobiertoCommon::CustomField.where(instance: self).sorted
    end

    private

    def progress_countable_status_ids
      @progress_countable_status_ids ||= if configuration_data&.key?("progress_countable_status_ids") && (ids = configuration_data["progress_countable_status_ids"]).present?
        ids
      else
        []
      end
    end

  end
end
