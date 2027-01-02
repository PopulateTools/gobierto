# frozen_string_literal: true

Rails.autoloaders.each do |autoloader|
  autoloader.inflector.inflect(
    "es_query_builder" => "ESQueryBuilder",
    "csv_renderer" => "CSVRenderer"
  )

  autoloader.ignore(Rails.root.join("lib/generators/gobierto_module/gobierto_module_generator.rb"))
  # config/initializers/liquid.rb requires these files: they extend classes of the liquid gems
  autoloader.ignore(Rails.root.join("lib/liquid"))
end
