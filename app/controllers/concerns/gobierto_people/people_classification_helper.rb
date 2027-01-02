# frozen_string_literal: true

module GobiertoPeople
  module PeopleClassificationHelper
    extend ActiveSupport::Concern

    PRESENT_GROUPS_CACHE_TTL = 12.hours

    private

    def set_present_groups(relation=nil)
      relation ||= current_site.people.active
      @present_groups = relation.presence_by_group_type
    end

    def set_present_groups_with_published_activities(relation=nil)
      set_present_groups(relation)

      categories_and_parties_with_activities = cache_service.fetch(
        ["present_groups_with_published_activities", present_groups_cache_version],
        expires_in: PRESENT_GROUPS_CACHE_TTL
      ) do
        people_table = GobiertoPeople::Person.table_name
        GobiertoCalendars::Event
          .published
          .by_site(current_site)
          .person_events
          .joins("INNER JOIN #{people_table} ON collection_items.container_id = #{people_table}.id")
          .distinct
          .pluck("#{people_table}.category", "#{people_table}.party")
      end

      categories_with_activities = categories_and_parties_with_activities.map(&:first).compact.uniq
      parties_with_activities = categories_and_parties_with_activities.map(&:last).compact.uniq

      GobiertoPeople::Person.categories.each do |type, value|
        @present_groups[type] = categories_with_activities.include?(value) if @present_groups[type]
      end

      GobiertoPeople::Person.parties.each do |type, value|
        @present_groups[type] = parties_with_activities.include?(value) if @present_groups[type]
      end
    end

    # Changes whenever an event of the site is published, edited or archived,
    # or a person of the site changes category or party.
    def present_groups_cache_version
      last_event_update = GobiertoCalendars::Event.with_deleted.by_site(current_site).maximum(:updated_at)
      last_person_update = current_site.people.maximum(:updated_at)

      [last_event_update, last_person_update].map { |time| time&.utc&.to_fs(:usec) }.join("-")
    end
  end
end
