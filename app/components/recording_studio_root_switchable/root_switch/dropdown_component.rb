# frozen_string_literal: true

module RecordingStudioRootSwitchable
  module RootSwitch
    # FlatPack dropdown labelled with the current workspace.
    # The phone row for a collapsing button group is the same collapse hosts
    # drop into their own menu.
    class DropdownComponent < FlatPack::Button::Dropdown::Component
      NAME_CLASS = "inline-block max-w-[9rem] truncate align-middle"

      def initialize(menu_rows:, compact: nil, compact_chrome: nil, badge_size: nil, **system_arguments)
        @menu_rows = menu_rows
        @compact = CompactTrigger.normalize!(compact)
        @compact_chrome = CompactTrigger.normalize_chrome!(compact_chrome)
        @button_size = CompactTrigger.resolved_button_size(system_arguments[:size])
        @badge_size = CompactTrigger.resolve_badge_size!(
          badge_size: badge_size,
          compact_chrome: @compact_chrome,
          button_size: @button_size
        )
        super(**parent_dropdown_arguments(system_arguments))
      end

      attr_reader :menu_rows, :compact, :compact_chrome, :badge_size

      def before_render
        with_leading { compact_leading } if compact?
        with_trigger_label { visible_name } unless compact == :always
        menu_html(render(RowsComponent.new(menu_rows: menu_rows)))
        helpers.recording_studio_capture_new_root_modal(menu_rows)
        super
      end

      def menu_row
        render(ListComponent.new(menu_rows: menu_rows))
      end

      private

      def parent_dropdown_arguments(system_arguments)
        system_arguments.delete(:text)
        system_arguments.delete(:disabled)
        apply_compact_options!(system_arguments)
        {
          text: menu_rows.current_label,
          disabled: menu_rows.switch_rows.empty? && !menu_rows.new_root_offered?,
          **with_trigger_attributes(system_arguments)
        }
      end

      def apply_compact_options!(system_arguments)
        return unless compact?

        system_arguments[:icon_only] = CompactTrigger.icon_only_for(compact)
        system_arguments[:round] = true
        system_arguments[:style] = CompactTrigger::BARE_STYLE if compact_chrome == :bare
        system_arguments[:show_chevron] = false if compact == :always
      end

      def with_trigger_attributes(system_arguments)
        attrs = (system_arguments[:trigger_attributes] || {}).dup
        attrs[:title] = menu_rows.current_label if attrs[:title].blank?
        apply_compact_aria(attrs) if compact?
        system_arguments.merge(trigger_attributes: attrs)
      end

      def apply_compact_aria(attrs)
        aria = (attrs[:aria] || {}).dup
        aria[:label] = menu_rows.current_label if aria[:label].blank?
        attrs[:aria] = aria
      end

      def compact?
        !compact.nil?
      end

      def visible_name
        content_tag(:span, menu_rows.current_label, class: NAME_CLASS)
      end

      def compact_leading
        render(FlatPack::Avatar::Component.new(**compact_avatar_arguments))
      end

      def compact_avatar_arguments
        initials = compact_initials
        {
          size: badge_size,
          show_tooltip: false,
          **compact_avatar_identity(initials)
        }
      end

      def compact_avatar_identity(initials)
        if initials.present?
          { initials: initials }
        else
          { icon: CompactTrigger::FALLBACK_ICON }
        end
      end

      def compact_initials
        return if menu_rows.none_selected?

        CompactTrigger.initials(menu_rows.current_label)
      end
    end
  end
end
