# frozen_string_literal: true

# ABOUTME: Indexes the latest update of the events of a site.
# ABOUTME: GobiertoPeople::PeopleClassificationHelper versions its cache with it on every request.

class AddSiteIdUpdatedAtIndexToGcEvents < ActiveRecord::Migration[6.1]
  disable_ddl_transaction!

  # The version reads archived events too, so archiving one expires the cache:
  # SELECT MAX(updated_at) FROM gc_events WHERE site_id = ?
  def change
    add_index :gc_events, [:site_id, :updated_at],
              name: "index_gc_events_on_site_id_and_updated_at",
              algorithm: :concurrently
  end
end
