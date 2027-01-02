# frozen_string_literal: true

Geocoder.configure(
  lookup: :google,
  api_key: ENV.fetch("GOOGLE_MAPS_GEOCODING_API_KEY", ""),
  timeout: 5,
  units: :km,
  cache: Geocoder::CacheStore::Generic.new(Rails.cache, {})
)
