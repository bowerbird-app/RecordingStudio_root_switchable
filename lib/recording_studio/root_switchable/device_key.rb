# frozen_string_literal: true

require "securerandom"

module RecordingStudio
  module RootSwitchable
    module DeviceKey
      class Unavailable < StandardError; end

      class << self
        def read(controller:, cookies: nil)
          return Current.device_key if Current.device_key.present?

          encrypted_cookie_jar(controller:, cookies:)[cookie_name].presence
        end

        def resolve(controller:, persist:, cookies: nil)
          persist ? fetch(controller:, cookies:) : read(controller:, cookies:)
        end

        def fetch(controller:, cookies: nil)
          existing_key = read(controller:, cookies:)
          return existing_key if existing_key.present?

          generated_key = SecureRandom.uuid
          cookie_options = RecordingStudioRootSwitchable.configuration.resolved_device_key_cookie_options
          encrypted_cookie_jar(controller:, cookies:)[cookie_name] = cookie_options.merge(value: generated_key)
          generated_key
        end

        private

        def cookie_name
          RecordingStudioRootSwitchable.configuration.device_key_cookie_name
        end

        def encrypted_cookie_jar(controller:, cookies:)
          cookie_jar = cookies || cookies_from(controller)
          raise Unavailable, "device key cookies are unavailable" unless cookie_jar

          cookie_jar.respond_to?(:encrypted) ? cookie_jar.encrypted : cookie_jar
        end

        def cookies_from(controller)
          return unless controller
          return unless controller.respond_to?(:cookies, true)

          controller.send(:cookies)
        end
      end
    end
  end
end
