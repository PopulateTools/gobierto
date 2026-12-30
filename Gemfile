# frozen_string_literal: true

source "https://rubygems.org"

ruby RUBY_VERSION

gem "actionpack-action_caching"
gem "active_model_serializers"
gem "bcrypt", "~> 3.1.22"
gem "cookies_eu"
gem "dalli"
gem "hashie"
gem "ine-places"
gem "jbuilder", "~> 2.5"
gem "mechanize"
gem "meta-tags"
gem "paper_trail", "~> 17.0.1"
gem "paranoia"
gem "pg", "~> 1.1"
gem "rails", "~> 8.1.4"

# json 3 raises an error when a hash has the same key as a string and as a symbol
gem "json", "~> 2.21"
gem "redcarpet", require: true
gem "responders"
gem "ruby_px"
gem "before_renders"
gem "bootsnap"
gem "truncate_html"
gem "rake", "~> 13.0"

# Frontend
gem "i18n-js", ">= 3.0.0.rc11" # required to i18n-tasks

# Bundlers
gem "jsbundling-rails"
gem 'sprockets-rails', :require => 'sprockets/railtie'

# Background processing
gem "sidekiq", "~> 7.3"
gem "sidekiq-monitor-stats"

# AWS SDK client
gem "aws-sdk-s3", "~> 1"

# AWS SES client
gem "aws-ses", git: "https://github.com/zebitex/aws-ses.git", ref: "78-sigv4-problem"

# Calendar view component
gem "simple_calendar", "~> 3.1"

# Search client
gem "pg_search"

# Search client indexing sanitizer
gem "rails-html-sanitizer"

# Pagination
gem "kaminari", "~> 1.2"

# Captcha
gem "invisible_captcha"

# Redis
gem "redis"

# Translations
gem "json_translate"
gem "route_translator"

# Liquid
gem "liquid", "~> 4.0"
gem "liquid-rails", git: "https://github.com/maierru/liquid-rails.git"

# Google API
gem "geocoder", ">= 1.8.2"
gem "google-api-client"

# Microsoft Exchange calendars
gem "exchanger"

# Web Services: Alcobendas, Valencia
gem "savon", "~> 2.18.1"

# Gobierto budgets data
gem "gobierto_budgets_data", git: "https://github.com/PopulateTools/gobierto_budgets_data.git"

# API
gem "rubyXL"

# Performance
gem "appsignal", "~> 5.0"

# Auth strategies
gem "net-ldap"
gem "ladle"

# Detect encoding
gem "charlock_holmes"

# CORS support
gem "rack-cors"

# Redirections
gem 'rack-rewrite'

# Log
gem "lograge"

# Gobierto Data query analyzer
gem "pg_query", "~> 6.2"

# Gems required by Ruby 3
gem 'rexml'
gem 'net-smtp', require: false
gem 'net-pop', require: false
gem 'matrix'
gem "webrick", "~> 1.8"
gem 'prime'
gem 'net-imap'
gem 'base64', '~> 0.2.0'

# Gems that Ruby 4.0 does not include
gem "bigdecimal"
gem "csv"
gem "logger"
gem "ostruct"
gem "pstore" # googleauth needs it to store the tokens of Google Calendar

# Debugging
gem "pry"
gem "pry-rails"


# Use as app server in all environments
gem "puma"

# Rate limit protection
gem 'rack-attack'

group :development, :test do
  gem "i18n-tasks", "~> 1.1"
  # https://world.hey.com/lewis/run-multiple-rails-apps-with-puma-dev-67b1c10f
end

group :test do
  gem "capybara"
  gem "capybara-email"
  gem "simplecov"
  gem "simplecov-cobertura", "~> 3.2"
  gem "launchy"
  gem "minitest", "~> 5.27"
  gem "minitest-reporters"
  gem "minitest-retry"
  gem "minitest-stub_any_instance"
  gem "minitest-stub-const"
  gem "minitest-ci"
  gem "mocha"
  gem "selenium-webdriver"
  gem "spy"
  gem "timecop"
  gem "vcr"
  gem "webmock"
end

group :development do
  gem "rubocop"
  gem "listen"
  gem "foreman"
  gem "rb-readline"
end
