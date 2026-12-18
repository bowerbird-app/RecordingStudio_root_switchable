# frozen_string_literal: true

module RecordingStudio
  module RootSwitchable
    class Current < ActiveSupport::CurrentAttributes
      attribute :actor,
                :available_roots_cache,
                :device_key,
                :resolution_cache,
                :root_recordable,
                :root_recording,
                :scope,
                :scope_key,
                :selection

      def self.request_cache_key(scope_key:, actor:, device_key:)
        [
          scope_key.to_s,
          actor_cache_identity(actor),
          device_cache_identity(device_key)
        ].join("\u001f")
      end

      def self.actor_cache_identity(actor)
        return "nil" if actor.nil?

        if defined?(ActiveRecord::Base) && actor.is_a?(ActiveRecord::Base) && actor.id.present?
          return "#{actor.class.name}:#{actor.id}"
        end

        "#{actor.class.name}:#{actor.object_id}"
      end

      def self.device_cache_identity(device_key)
        device_key.nil? ? "nil" : device_key.to_s
      end

      def root
        root_recording
      end

      def root=(value)
        self.root_recording = value
      end

      def cached_available_roots_for(cache_key)
        available_roots_cache&.[](cache_key)
      end

      def store_available_roots(cache_key, roots)
        self.available_roots_cache ||= {}
        available_roots_cache[cache_key] = roots
      end

      def cached_resolution_for(cache_key)
        resolution_cache&.[](cache_key)
      end

      def store_resolution(cache_key, result)
        self.resolution_cache ||= {}
        resolution_cache[cache_key] = result
      end

      def clear_request_caches!
        self.available_roots_cache = nil
        self.resolution_cache = nil
      end
    end
  end
end
