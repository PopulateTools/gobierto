# frozen_string_literal: true

module GobiertoPlans
  class IndicatorDataDecorator < BaseDecorator

    attr_reader :plan, :collection

    def initialize(plan)
      @plan = plan
      @collection = sorted_indicators
      @columns = 0
    end

    def csv
      lines = []
      CSV.generate do |csv|
        collection.each do |item|
          lines.concat(csv_row(item))
        end
        # need iterate again because header length is dynamic
        csv << csv_header
        lines.each do |line|
          csv << line.concat(Array.new(csv_header.size - line.size, nil))
        end
      end.force_encoding("utf-8")
    end

    private

    # Same order as the projects of the plan, and the position of the fields inside each project
    def sorted_indicators
      plan.indicators
          .joins("INNER JOIN #{Node.table_name} ON #{Node.table_name}.id = custom_field_records.item_id AND custom_field_records.item_type = '#{Node.name}'")
          .order("#{Node.table_name}.position", "#{Node.table_name}.id", "custom_fields.position", "custom_field_records.id")
    end

    def csv_header
      header = %w(Node.Title Node.external_id custom_field)
      1.upto(@columns) do |index|
        header << "col_#{index}"
      end
      header
    end

    def values_keeping_order(object, record)
      attributes_in_order = object.custom_field.options.dig("configuration", "plugin_configuration", "columns").map { |r| r["id"] }
      attributes_in_order.map do |key|
        record[key]
      end
    end

    def csv_row(object)
      current_columns = object.value.first&.size || 0
      @columns = current_columns if current_columns > @columns
      values = object.payload[object.custom_field.uid.to_s].map do |record|
        values_keeping_order(object, record)
      end

      values.map do |value|
        [
          object.item.name,
          object.item.external_id, # N+1 because it is polymorphic
          object.custom_field.uid
        ].concat(value)
      end
    end

  end
end
