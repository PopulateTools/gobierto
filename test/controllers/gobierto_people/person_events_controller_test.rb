# frozen_string_literal: true

require "test_helper"

class GobiertoPeople::PersonEventsControllerTest < GobiertoControllerTest
  PRESENT_GROUPS_QUERY = /SELECT DISTINCT "gp_people"."category", "gp_people"."party"/

  def site
    @site ||= sites(:madrid)
  end

  def teardown
    Timecop.return
    super
  end

  def count_present_groups_queries(&block)
    count = 0
    callback = ->(_name, _start, _finish, _id, payload) { count += 1 if payload[:sql].match?(PRESENT_GROUPS_QUERY) }
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record", &block)
    count
  end

  def test_index_reuses_the_cached_categories_and_parties_with_published_events
    with_current_site(site) do
      queries = count_present_groups_queries do
        get gobierto_people_events_path
        get gobierto_people_events_path(date: Time.zone.today.to_s)
      end

      assert_response :success
      assert_equal 1, queries
    end
  end

  def test_index_keeps_the_cached_categories_and_parties_for_twelve_hours
    with_current_site(site) do
      queries = count_present_groups_queries do
        get gobierto_people_events_path
        Timecop.travel(11.hours.from_now)
        get gobierto_people_events_path
      end

      assert_equal 1, queries
    end
  end

  def test_index_recomputes_the_categories_and_parties_once_the_cache_expires
    with_current_site(site) do
      queries = count_present_groups_queries do
        get gobierto_people_events_path
        Timecop.travel(13.hours.from_now)
        get gobierto_people_events_path
      end

      assert_equal 2, queries
    end
  end

  def test_index_recomputes_the_categories_and_parties_when_an_event_is_published
    with_current_site(site) do
      queries = count_present_groups_queries do
        get gobierto_people_events_path
        gobierto_calendars_events(:richard_pending).published!
        get gobierto_people_events_path
      end

      assert_equal 2, queries
    end
  end

  def test_index_recomputes_the_categories_and_parties_when_an_event_is_archived
    with_current_site(site) do
      queries = count_present_groups_queries do
        get gobierto_people_events_path
        gobierto_calendars_events(:richard_published).destroy
        get gobierto_people_events_path
      end

      assert_equal 2, queries
    end
  end

  def test_index_recomputes_the_categories_and_parties_when_a_person_changes_party
    with_current_site(site) do
      queries = count_present_groups_queries do
        get gobierto_people_events_path
        gobierto_people_people(:neil).government!
        get gobierto_people_events_path
      end

      assert_equal 2, queries
    end
  end

  def test_index_caches_the_categories_and_parties_of_each_site_separately
    with_current_site(site) { get gobierto_people_events_path }

    cached_keys = Rails.cache.instance_variable_get(:@data).keys.grep(/present_groups/)

    assert_equal 1, cached_keys.size
    assert cached_keys.first.start_with?("#{GobiertoPeople.cache_base_key}#{site.id}/present_groups_with_published_activities/")
  end
end
