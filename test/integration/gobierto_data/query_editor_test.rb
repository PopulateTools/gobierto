# frozen_string_literal: true

require "test_helper"

module GobiertoData
  class QueryEditorTest < ActionDispatch::IntegrationTest
    def site
      @site ||= sites(:madrid)
    end

    def users_dataset
      @users_dataset ||= gobierto_data_datasets(:users_dataset)
    end

    def events_dataset
      @events_dataset ||= gobierto_data_datasets(:events_dataset)
    end

    def test_enter_does_not_run_a_recent_query_when_the_list_is_closed
      with(site: site, js: true) do
        visit editor_path(users_dataset)
        assert has_css?("table tr") # the first query, which also fills the editor
        run_query "SELECT id FROM users LIMIT 1"

        toggle_recent_queries
        assert has_css?(".gobierto-data-sql-editor-recent-queries")
        toggle_recent_queries
        assert has_no_css?(".gobierto-data-sql-editor-recent-queries")

        write_query "SELECT name FROM users LIMIT 2"
        find(".gobierto-data-title-dataset").click
        page.driver.browser.action.send_keys(:enter).perform

        refute has_query?("SELECT id FROM users LIMIT 1", wait: 1)
        assert has_query?("SELECT name FROM users LIMIT 2")
      end
    end

    def test_toolbar_works_after_going_back_to_the_editor
      with(site: site, js: true) do
        visit editor_path(users_dataset)
        assert has_css?(".btn-sql-editor")

        find(".gobierto-data-sidebar-datasets-name", text: events_dataset.name).click
        assert has_css?(".gobierto-data-title-dataset", text: events_dataset.name)
        page.go_back until has_css?(".gobierto-data-title-dataset", text: users_dataset.name, wait: 1)
        assert has_css?(".gobierto-data-sets-nav--tab.is-active", text: "Data")

        toggle_recent_queries
        assert has_css?(".gobierto-data-sql-editor-recent-queries")
      end
    end

    private

    def editor_path(dataset)
      "#{gobierto_data_root_path}/#{dataset.slug}/editor"
    end

    def toggle_recent_queries
      find(".btn-sql-editor .fa-history").click
    end

    def write_query(query)
      editor = find(".CodeMirror")
      editor.click
      editor.execute_script("this.CodeMirror.setValue('')")
      page.driver.browser.action.send_keys(query).perform
    end

    def run_query(query)
      write_query(query)
      find(".btn-sql-editor", text: "Run").click
      assert has_css?("table tr", count: 2)
    end

    def has_query?(query, **options)
      has_css?(".CodeMirror", **options) { |editor| editor.evaluate_script("this.CodeMirror.getValue()") == query }
    end
  end
end
