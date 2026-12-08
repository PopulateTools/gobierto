# frozen_string_literal: true

module GobiertoPeople
  module Api
    module V1
      class BaseController < ApiBaseController

        before_action { module_enabled!(current_site, "GobiertoPeople", false) }

        private

        def cache_service
          @cache_service ||= GobiertoCommon::CacheService.new(current_site, "GobiertoPeople")
        end

      end
    end
  end
end
