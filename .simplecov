# frozen_string_literal: true

if ENV["CI"]
  # Bundler.require loads simplecov, and with it this file, before simplecov-cobertura
  require "simplecov-cobertura"

  SimpleCov.configure do
    load_profile "rails"

    skip "/config/"
    skip "/db/"
    skip "/test/"
    skip "/docs/"
    skip "/node_modules/"
    skip "/log/"
    skip "/public/"
    skip "/script/"
    skip "/bin/"

    group "Cells", "app/cells"
    group "Controllers", "app/controllers"
    group "Decorators", "app/decorators"
    group "Extensions", "app/extensions"
    group "Forms", "app/forms"
    group "Helpers", "app/helpers"
    group "Importers", "app/importers"
    group "Jobs", "app/jobs"
    group "Mailers", "app/mailers"
    group "Models", "app/models"
    group "Policies", "app/policies"
    group "Presenters", "app/presenters"
    group "PubSub", "app/pub_sub"
    group "Queries", "app/queries"
    group "Repositories", "app/repositories"
    group "Serializers", "app/serializers"
    group "Services", "app/services"
    group "Views", "app/views"

    merge_timeout 1800
    formatter SimpleCov::Formatter::CoberturaFormatter
  end
end
