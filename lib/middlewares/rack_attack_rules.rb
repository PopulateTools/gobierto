# frozen_string_literal: true

# Policy for Rack::Attack: which requests are exempt from rate limiting, which
# are limited, and with what budget. Installed from
# config/initializers/rack_attack.rb.
#
# Every limit and period reads an environment variable, so a limit can be
# widened, narrowed or switched off in production with a config change and a
# restart, without a deploy.
module RackAttackRules
  # Agenda routes are declared with a string path, so route_translator leaves
  # the segment untranslated and only adds the locale prefix. The trailing group
  # accepts "." so that /agendas.json is covered too.
  AGENDAS_PATH = %r{\A(?:/(?:es|en|ca))?/agendas(?:[/.]|\z)}

  # gobierto_budgets is not inside `localized do`, so its paths never carry a
  # locale prefix.
  BUDGETS_EXECUTION_PATH = %r{\A/presupuestos/ejecucion(?:[/.]|\z)}
  NEGATIVE_YEAR_PATH = %r{\A/presupuestos/ejecucion/-\d+\z}

  # A page of the observatory reads its charts from this API with about 50
  # requests at once, more than the burst limit allows.
  DATA_API_PATH = %r{\A/api/v1/data/}

  STATIC_PATH = %r{\A/(?:assets|packs|fonts|images|javascripts|stylesheets)/|\A/(?:favicon\.ico|robots\.txt)\z}

  # Crawlers that collect training data for language models. Each one crawls
  # from many addresses at once, so a per-address limit never stops it.
  AI_CRAWLER_USER_AGENT = /\b(GPTBot|ClaudeBot|CCBot|PerplexityBot|Bytespider|Amazonbot|meta-externalagent)\b/i

  DEFAULTS = {
    "REQ_BURST" => { limit: 20, period: 10 },
    "REQ_SUSTAINED" => { limit: 1000, period: 3600 },
    "AGENDAS" => { limit: 10, period: 10 },
    "AGENDAS_BOGUS_DATE" => { limit: 10, period: 3600 },
    "BUDGETS_EXECUTION" => { limit: 10, period: 10 },
    "DATA_API" => { limit: 100, period: 10 },
    "AI_CRAWLERS" => { limit: 30, period: 60 }
  }.freeze

  class << self
    def install!
      install_safelists
      install_blocklists
      install_path_throttles
      install_address_throttles
    end

    def enabled?
      configured = ENV["RACK_ATTACK_ENABLED"].presence
      return ActiveModel::Type::Boolean.new.cast(configured) if configured

      Rails.env.production? || Rails.env.staging?
    end

    def limit_for(key)
      Integer(ENV["RACK_ATTACK_#{key}_LIMIT"].presence || DEFAULTS.fetch(key)[:limit])
    end

    def period_for(key)
      Integer(ENV["RACK_ATTACK_#{key}_PERIOD"].presence || DEFAULTS.fetch(key)[:period]).seconds
    end

    # Parsed once per configured value: this runs on every request. The source
    # is assigned after the ranges so that a concurrent caller recomputes them
    # instead of reading the memo before it holds a value.
    def safelisted_ranges
      configured = ENV.fetch("RACK_ATTACK_SAFELIST_IPS", "")
      return @safelisted_ranges if @safelisted_ranges_source == configured

      @safelisted_ranges = configured.split(",").filter_map do |entry|
        IPAddr.new(entry.strip)
      rescue StandardError
        nil
      end
      @safelisted_ranges_source = configured
      @safelisted_ranges
    end

    # Rack only reads X-Forwarded-For when the peer is a private address, a
    # proxy of ours. ActionDispatch::RemoteIp prefers the header over a public
    # peer, so a client sending a different forged address on every request
    # would land in a fresh bucket each time and never be limited.
    def client_ip(request)
      request.ip
    end

    def private_ip?(ip)
      return false if ip.blank?

      address = IPAddr.new(ip)
      ActionDispatch::RemoteIp::TRUSTED_PROXIES.any? { |proxy| proxy.include?(address) }
    rescue ArgumentError
      false
    end

    def safelisted_ip?(ip)
      return false if ip.blank?

      address = IPAddr.new(ip)
      safelisted_ranges.any? { |range| range.include?(address) }
    rescue ArgumentError
      false
    end

    def ai_crawler(request)
      request.user_agent.to_s[AI_CRAWLER_USER_AGENT, 1]&.downcase
    end

    def read_request?(request)
      request.get? || request.head?
    end

    def data_api_read?(request)
      read_request?(request) && DATA_API_PATH.match?(request.path)
    end

    # Same window and same parser as
    # GobiertoPeople::DatesRangeHelper#calendar_date_params_within_window?, so
    # the middleware and the controller cannot disagree about what is out of
    # range.
    def agendas_bogus_date?(request)
      window = GobiertoPeople::DatesRangeHelper.calendar_date_window

      GobiertoPeople::DatesRangeHelper::CALENDAR_WINDOW_PARAM_NAMES.any? do |key|
        raw = request.GET[key]
        next false if raw.blank?

        parsed = begin
          Time.zone.parse(raw.to_s)
        rescue StandardError
          nil
        end
        parsed.nil? || !window.cover?(parsed.to_date)
      end
    rescue Rack::QueryParser::ParameterTypeError, Rack::QueryParser::InvalidParameterError
      # A query string such as ?date=1&date[x]=2 cannot be parsed at all. It is
      # not a calendar request a browser makes, and letting the exception escape
      # a middleware means a 500.
      true
    end

    private

    def install_safelists
      # Assets are normally served from asset_host, but if the app ever serves
      # them a single page load would spend dozens of requests of the budget.
      Rack::Attack.safelist("static files") do |request|
        STATIC_PATH.match?(request.path)
      end

      # Deploy checks, container to container traffic and probes. There is no
      # public client behind these to rate limit.
      Rack::Attack.safelist("internal traffic") do |request|
        private_ip?(client_ip(request))
      end

      # Incident response: exempt the egress address of an affected customer
      # while their limit is fixed properly.
      Rack::Attack.safelist("configured ip allowlist") do |request|
        safelisted_ip?(client_ip(request))
      end
    end

    def install_blocklists
      # No legitimate link carries a negative year. The controller redirects
      # them anyway; this keeps the volume out of Rails.
      Rack::Attack.blocklist("negative year budget execution paths") do |request|
        NEGATIVE_YEAR_PATH.match?(request.path)
      end
    end

    def install_path_throttles
      # Configuration#throttled? stops at the first rule whose limit is
      # exceeded, so registering the path rules first means the log names the
      # most specific rule. A rule that returns no discriminator never touches
      # the cache, so a request outside those paths still costs two counters.
      throttle("ai crawlers by name", "AI_CRAWLERS") { |request| ai_crawler(request) }

      throttle("agendas by ip", "AGENDAS") do |request|
        client_ip(request) if read_request?(request) && AGENDAS_PATH.match?(request.path)
      end

      throttle("agendas with bogus dates by ip", "AGENDAS_BOGUS_DATE") do |request|
        if read_request?(request) && AGENDAS_PATH.match?(request.path) && agendas_bogus_date?(request)
          client_ip(request)
        end
      end

      throttle("budgets execution by ip", "BUDGETS_EXECUTION") do |request|
        client_ip(request) if read_request?(request) && BUDGETS_EXECUTION_PATH.match?(request.path)
      end

      throttle("data api reads by ip", "DATA_API") { |request| client_ip(request) if data_api_read?(request) }
    end

    def install_address_throttles
      throttle("requests by ip burst", "REQ_BURST") { |request| client_ip(request) unless data_api_read?(request) }
      throttle("requests by ip sustained", "REQ_SUSTAINED") { |request| client_ip(request) }
    end

    def throttle(name, key, &block)
      Rack::Attack.throttle(name, { limit: limit_for(key), period: period_for(key) }, &block)
    end
  end
end
