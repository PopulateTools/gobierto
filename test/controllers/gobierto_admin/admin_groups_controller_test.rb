# frozen_string_literal: true

require "test_helper"

module GobiertoAdmin
  class AdminGroupsControllerTest < GobiertoControllerTest
    def site
      @site ||= sites(:madrid)
    end

    def setup
      super
      sign_in_admin(gobierto_admin_admins(:nick))
    end

    def teardown
      super
      sign_out_admin
    end

    # The names have to be the ones of the page: they are what the browser sends
    def field_name(selector)
      css_select(selector).first["name"]
    end

    def test_create_saves_the_actions_of_the_modules_of_the_form
      with_current_site(site) do
        get new_admin_admin_group_url

        fields = [
          ["admin_group[name]", "Budgets and plans"],
          [field_name("#modules_actions_GobiertoBudgets"), "manage"],
          [field_name("#modules_action_gobierto_plans_create_projects"), ""],
          [field_name("#modules_action_gobierto_plans_create_projects"), "create_projects"],
          [field_name("#modules_action_gobierto_plans_view_projects_all"), "view_projects_all"]
        ]
        post admin_admin_groups_url, params: URI.encode_www_form(fields)

        assert_redirected_to admin_admin_groups_path
      end

      permissions = AdminGroup.find_by!(name: "Budgets and plans").modules_permissions

      assert_equal(
        [%w(gobierto_budgets manage), %w(gobierto_plans create_projects), %w(gobierto_plans view_projects_all)],
        permissions.pluck(:resource_type, :action_name).sort
      )
    end
  end
end
