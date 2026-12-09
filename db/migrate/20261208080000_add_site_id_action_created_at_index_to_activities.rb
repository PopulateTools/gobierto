# frozen_string_literal: true

# ABOUTME: Indexes the latest activity of an action in a site.
# ABOUTME: GobiertoBudgets::SiteStats scanned activities backwards by created_at without it.

class AddSiteIdActionCreatedAtIndexToActivities < ActiveRecord::Migration[6.1]
  disable_ddl_transaction!

  def change
    add_index :activities, [:site_id, :action, :created_at],
              order: { created_at: :desc },
              name: "index_activities_on_site_id_and_action_and_created_at",
              algorithm: :concurrently
  end
end
