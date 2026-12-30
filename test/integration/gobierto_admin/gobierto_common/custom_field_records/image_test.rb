# frozen_string_literal: true

require "test_helper"

module GobiertoAdmin
  module GobiertoCommon
    module CustomFieldRecord
      class ImageTest < ActionDispatch::IntegrationTest
        def plan
          @plan ||= gobierto_plans_plans(:strategic_plan)
        end

        def project
          @project ||= gobierto_plans_nodes(:political_agendas)
        end

        def admin
          @admin ||= gobierto_admin_admins(:nick)
        end

        def site
          @site ||= sites(:madrid)
        end

        def create_only_an_image_field
          ::GobiertoCommon::CustomField.destroy_all
          ::GobiertoCommon::CustomField.image.create!(
            site: site,
            class_name: "GobiertoPlans::Node",
            name_translations: { en: "Cover", es: "Portada" },
            uid: "cover"
          )
        end

        def test_update_project_with_an_image
          create_only_an_image_field

          with(site: site, admin: admin) do
            visit edit_admin_plans_plan_project_path(plan, project)

            within "form" do
              attach_file "cover", Rails.root.join("test/fixtures/files/sites/logo-madrid.png")
              within("div.widget_save_v2.editor") { click_button "Save" }
            end

            assert has_message? "Project updated correctly."
            assert_includes ::GobiertoCommon::CustomFieldRecord.find_by(item: project).value.to_s, "logo-madrid"
          end
        end
      end
    end
  end
end
