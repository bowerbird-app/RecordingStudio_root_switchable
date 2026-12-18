# frozen_string_literal: true

module RecordingStudio
  module RootSwitchable
    module Services
      class ScopeContext
        def initialize(configuration:, controller:, actor:, device_key:, scope_key:)
          @configuration = configuration
          @controller = controller
          @actor = actor
          @device_key = device_key
          @scope_key = scope_key
        end

        def resolve_scope
          @configuration.resolve_scope(
            key: @scope_key,
            controller: @controller,
            actor: @actor,
            device_key: @device_key
          )
        end

        def available_roots_for(scope)
          cache_key = request_cache_key(scope.key)
          cached = Current.cached_available_roots_for(cache_key)
          return cached unless cached.nil?

          roots = select_available_roots(scope)
          Current.store_available_roots(cache_key, roots)
          roots
        end

        def default_root_for(scope, roots)
          default_root = scope.default_root_for(**scope_arguments, roots: roots)
          return default_root if default_root.present? && RootId.find_in(roots, default_root.id)

          roots.first
        end

        private

        def select_available_roots(scope)
          candidates = scope.available_roots_for(**scope_arguments)
          return filter_with_authorized_root_ids(scope, candidates) if batch_root_access?(scope)

          candidates.select { |root_recording| permitted_root?(scope, root_recording) }
        end

        def permitted_root?(scope, root_recording)
          scope.valid?(**scope_arguments, recording: root_recording) &&
            scope.allowed?(**scope_arguments, recording: root_recording)
        end

        def batch_root_access?(scope)
          scope.default_access_check? && authorized_root_ids_supported?
        end

        def authorized_root_ids_supported?
          return false unless defined?(::RecordingStudioAccessible)

          accessible = ::RecordingStudioAccessible
          return false unless accessible.respond_to?(:authorized_root_recording_ids)
          return true unless accessible.respond_to?(:authorized_root_recording_ids_supported?)

          accessible.authorized_root_recording_ids_supported?
        end

        def filter_with_authorized_root_ids(scope, candidates)
          return [] if @actor.blank?

          authorized_ids = authorized_root_id_set
          candidates.select do |root_recording|
            scope.valid?(**scope_arguments, recording: root_recording) &&
              authorized_ids.include?(root_recording.id.to_s)
          end
        rescue StandardError => e
          log_access_batch_failure(e)
          []
        end

        def authorized_root_id_set
          relation = ::RecordingStudioAccessible.authorized_root_recording_ids(actor: @actor, role: :view)
          ids = relation.respond_to?(:pluck) ? relation.pluck(:id) : Array(relation)
          ids.each_with_object(Set.new) { |id, set| set << id.to_s }
        end

        def request_cache_key(scope_key)
          Current.request_cache_key(scope_key: scope_key, actor: @actor, device_key: @device_key)
        end

        def scope_arguments
          {
            controller: @controller,
            actor: @actor,
            device_key: @device_key
          }
        end

        def log_access_batch_failure(error)
          return unless defined?(Rails) && Rails.respond_to?(:env) && !Rails.env.production?
          return unless Rails.respond_to?(:logger) && Rails.logger

          Rails.logger.warn(
            "RecordingStudio::RootSwitchable access batch failed #{error.class}: #{error.message}"
          )
        end
      end
    end
  end
end
