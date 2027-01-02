# frozen_string_literal: true

require "test_helper"

module GobiertoInvestments
  class ProjectsMapTest < ActionDispatch::IntegrationTest
    def site
      @site ||= sites(:madrid)
    end

    def pool
      @pool ||= gobierto_investments_projects(:public_pool_project)
    end

    def library
      @library ||= gobierto_investments_projects(:public_library_project)
    end

    # The page reads its fields from app/javascript/gobierto_investments/webapp/conf
    def setup
      super
      create_field("wkt", :string, pool => "POINT(2.44 41.54)", library => "POLYGON((2.45 41.55, 2.46 41.55, 2.46 41.56, 2.45 41.55))")
      phases = site.projects.index_with { terms(:dc).id.to_s }.merge(library => terms(:marvel).id.to_s)
      create_field("estat", :vocabulary_options, phases)
    end

    def test_projects_are_drawn_on_the_map
      with(site: site, js: true) do
        visit gobierto_investments_root_path

        assert has_css?(".leaflet-marker-icon", count: 1)
        assert has_css?(".leaflet-overlay-pane path", count: 1)
        assert has_css?(".leaflet-control-attribution", text: "OpenStreetMap")
        assert has_button?("Tour virtual", class: "btn-tour-virtual")
      end
    end

    def test_marker_opens_a_card_that_links_to_the_project
      with(site: site, js: true) do
        visit gobierto_investments_root_path

        find(".leaflet-marker-icon").click
        within ".investments-home-main--map-popup" do
          click_link pool.title
        end

        assert has_current_path?("/inversiones/proyectos/#{pool.id}")
      end
    end

    def test_map_shows_only_the_filtered_projects
      with(site: site, js: true) do
        visit gobierto_investments_root_path
        assert has_css?(".leaflet-marker-icon", count: 1)

        find("label", text: terms(:marvel).name, match: :first).click

        assert has_no_css?(".leaflet-marker-icon")
        assert has_css?(".leaflet-overlay-pane path", count: 1)
      end
    end

    def test_map_keeps_its_projects_after_changing_tabs
      with(site: site, js: true) do
        visit gobierto_investments_root_path
        assert has_css?(".leaflet-marker-icon", count: 1)

        all(".investments-home-nav--tab")[1].click
        assert has_no_css?(".leaflet-container")
        all(".investments-home-nav--tab")[0].click

        assert has_css?(".leaflet-marker-icon", count: 1)
        assert has_css?(".leaflet-overlay-pane path", count: 1)
      end
    end

    # Each card is on the screen for only 3 seconds, and a slow browser misses it: only the last one stays
    def test_tour_goes_through_the_projects_and_links_to_them
      with(site: site, js: true) do
        visit gobierto_investments_tour_path

        assert has_css?(".counter-elements-text", text: "2", wait: 30)
        assert has_css?(".maplibregl-marker", count: 1)
        # The API returns the projects without a fixed order
        last_project = [pool, library].find { |project| has_link?(project.title, wait: 0) }
        within(".container-card") { click_link last_project.title }

        assert has_current_path?("/inversiones/proyectos/#{last_project.id}")
      end
    end

    private

    def terms(name)
      gobierto_common_terms(:"#{name}_term")
    end

    def create_field(uid, type, values)
      field = site.custom_fields.create!(
        uid: uid,
        class_name: "GobiertoInvestments::Project",
        name_translations: { en: uid, es: uid },
        field_type: type,
        options: type == :vocabulary_options ? { configuration: { vocabulary_type: "single_select" }, vocabulary_id: terms(:dc).vocabulary_id } : {}
      )
      values.each { |project, value| field.records.create!(item: project, payload: { uid => value }) }
    end
  end
end
