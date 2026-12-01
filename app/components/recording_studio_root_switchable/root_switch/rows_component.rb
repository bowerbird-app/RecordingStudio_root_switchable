# frozen_string_literal: true

module RecordingStudioRootSwitchable
  module RootSwitch
    # Switch forms shared by the dropdown menu and the collapsed list.
    class RowsComponent < ViewComponent::Base
      def initialize(menu_rows:)
        super()
        @menu_rows = menu_rows
      end

      attr_reader :menu_rows
    end
  end
end
