# frozen_string_literal: true

module RecordingStudio
  module RootSwitchable
    module RequestCache
      module_function

      def install!
        [recording_class, access_class].compact.each { |model| install_on(model) }
      end

      def install_on(model)
        return unless model.respond_to?(:after_save)
        return if model.singleton_class.method_defined?(:root_switchable_request_cache?)

        model.class_eval do
          after_save { RecordingStudio::RootSwitchable::Current.clear_request_caches! }
          after_destroy { RecordingStudio::RootSwitchable::Current.clear_request_caches! }
        end
        model.define_singleton_method(:root_switchable_request_cache?) { true }
      end

      def recording_class
        "RecordingStudio::Recording".safe_constantize
      end

      def access_class
        "RecordingStudio::Access".safe_constantize
      end
    end
  end
end
