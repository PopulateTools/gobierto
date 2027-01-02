# frozen_string_literal: true

require "test_helper"

module GobiertoAdmin
  module GobiertoPlans
    module Dashboards
      class UpdateDashboardTest < ActionDispatch::IntegrationTest
        def site
          @site ||= sites(:madrid)
        end

        def admin
          @admin ||= gobierto_admin_admins(:nick)
        end

        def plan
          @plan ||= gobierto_plans_plans(:dashboards_plan)
        end

        def dashboard
          @dashboard ||= gobierto_dashboards_dashboards(:indicators)
        end

        def test_drag_a_new_widget_to_the_dashboard
          widgets = dashboard.widgets_configuration.size

          with(site: site, admin: admin, js: true) do
            visit admin_plans_plan_dashboards_path(plan)
            click_link dashboard.title

            assert has_css?(".vgl-item", count: widgets) { |widget| widget.rect.width > 200 }

            card = find(".dashboards-maker--small-card", text: "HTML")
            assert_equal "true", card["draggable"]

            drag_to_grid card
            assert has_css?(".vgl-item", count: widgets + 1)

            click_button "Save"
            assert has_button?("Save", disabled: true)

            # Out of this block the site is no longer stubbed, and a request in
            # progress would get a 403
            assert_equal widgets + 1, saved_widgets(widgets + 1)
          end
        end

        private

        # Selenium does not send the drag events of HTML
        def drag_to_grid(card)
          target = find(".vgl-layout").rect

          3.times do |step|
            card.execute_script(<<~JS, target.x + 50 + step * 20, target.y + 50)
              document.dispatchEvent(new DragEvent("dragover", { clientX: arguments[0], clientY: arguments[1] }))
              this.dispatchEvent(new DragEvent("drag", { bubbles: true }))
            JS
            sleep 0.2
          end
          card.execute_script('this.dispatchEvent(new DragEvent("dragend", { bubbles: true }))')
        end

        def saved_widgets(expected)
          20.times do
            break if dashboard.reload.widgets_configuration.size == expected

            sleep 0.2
          end

          dashboard.widgets_configuration.size
        end
      end
    end
  end
end
