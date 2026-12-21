# frozen_string_literal: true

require "test_helper"

class RootSwitchDropdownComponentTest < ViewComponent::TestCase
  test "default trigger keeps the name, truncates it, and omits the compact badge" do
    render_inline(dropdown(compact: nil))
    trigger = trigger_element

    assert_equal "Studio Workspace", trigger["title"]
    assert_nil trigger["aria-label"]
    name = trigger.at_css("span[class*='max-w-[9rem]']")
    assert_equal "Studio Workspace", name.text.strip
    assert_includes name["class"].split, "truncate"
    refute_includes name["class"].split, "hidden"
    assert_nil trigger.at_css(".fp-button__leading")
    refute_includes trigger["class"].to_s, "max-md:sr-only"
    assert_includes rendered_content, "Client Alpha"
    switch_button = Nokogiri::HTML5.fragment(rendered_content).at_css("button[type='submit'][role='menuitem']")
    assert_equal "clear", switch_button["data-fp-page-transition"]
  end

  test "below_md is a responsive icon-only trigger with the avatar in the leading slot" do
    render_inline(dropdown(compact: :below_md))
    trigger = trigger_element
    name = trigger.at_css("span[class*='max-w-[9rem]']")
    leading = trigger.at_css(".fp-button__leading")
    badge = compact_avatar(trigger)

    assert_equal "Studio Workspace", trigger["aria-label"]
    assert_equal "Studio Workspace", trigger["title"]
    assert_equal "ghost", trigger["data-fp-style"]
    assert_includes trigger["class"].to_s, "rounded-[var(--button-round-border-radius)]"
    assert_includes trigger["class"].to_s, "max-md:h-[var(--button-round-size-sm)]"
    assert_includes trigger["class"].to_s, "max-md:p-[var(--button-icon-only-padding-sm)]"
    assert_equal "Studio Workspace", name.text.strip
    refute_includes name["class"].split, "hidden"
    refute_includes name["class"].split, "md:inline-block"
    assert_includes name.parent["class"].to_s, "max-md:sr-only"
    assert_equal "SW", leading.text.strip
    assert_includes leading["class"].to_s, "max-md:absolute"
    assert_includes leading["class"].to_s, "md:h-6"
    assert_includes avatar_size_classes(badge), "h-8"
    assert_includes avatar_size_classes(badge), "w-8"
    refute_includes rendered_content, "rs-root-switch"
    assert trigger.at_css("[data-flat-pack--button-dropdown-target='chevron']")
    assert_includes chevron_slot(trigger)["class"].to_s, "max-md:hidden"
    assert_includes rendered_content, "Client Alpha"
  end

  test "always is an icon-only round trigger and keeps the accessible name" do
    render_inline(dropdown(compact: :always))
    trigger = trigger_element
    badge = compact_avatar(trigger)

    assert_equal "Studio Workspace", trigger["aria-label"]
    assert_equal "Studio Workspace", trigger["title"]
    assert_equal "ghost", trigger["data-fp-style"]
    assert_includes trigger["class"].to_s, "rounded-[var(--button-round-border-radius)]"
    assert_includes trigger["class"].to_s, "h-[var(--button-round-size-sm)]"
    assert_includes trigger["class"].to_s, "p-[var(--button-icon-only-padding-sm)]"
    assert_nil trigger.at_css("span[class*='max-w-[9rem]']")
    assert_equal "SW", badge.text.strip
    assert_includes trigger.at_css(".fp-button__leading")["class"].to_s, "absolute"
    assert_includes avatar_size_classes(badge), "h-8"
    refute_includes rendered_content, "rs-root-switch"
    assert_nil trigger.at_css("[data-flat-pack--button-dropdown-target='chevron']")
  end

  test "badge_size override uses FlatPack Avatar size classes" do
    render_inline(dropdown(compact: :always, badge_size: :md))
    badge = compact_avatar(trigger_element)

    assert_includes avatar_size_classes(badge), "h-10"
    assert_includes avatar_size_classes(badge), "w-10"
  end

  test "invalid badge_size raises through FlatPack Avatar" do
    error = assert_raises(ArgumentError) { dropdown(compact: :always, badge_size: :phone) }

    assert_match(/Invalid badge_size: :phone/, error.message)
  end

  test "default compact keeps the chevron" do
    render_inline(dropdown(compact: nil))
    trigger = trigger_element

    assert trigger.at_css("[data-flat-pack--button-dropdown-target='chevron']")
    refute_includes trigger["class"].to_s, "max-md:h-[var(--button-round-size-sm)]"
    refute_includes trigger["class"].to_s, "h-[var(--button-round-size-sm)]"
    refute_includes rendered_content, "rs-root-switch"
  end

  test "none selected compact trigger falls back to an icon" do
    rows = RecordingStudioRootSwitchable::RootSwitch::MenuRows.build(
      entries: [{id: "alpha", label: "Client Alpha"}],
      selected: nil,
      form_action: "/switch",
      return_to: "/placements",
      options: menu_options
    )

    render_inline(
      RecordingStudioRootSwitchable::RootSwitch::DropdownComponent.new(
        menu_rows: rows,
        compact: :always,
        style: :ghost,
        size: :sm
      )
    )
    trigger = trigger_element

    assert_equal "None selected", trigger["aria-label"]
    refute_equal "NS", compact_avatar(trigger)&.text&.strip
    assert trigger.at_css("svg path[d*='M2.25 21h19.5m-18-18v18']")
  end

  test "emoji name compact trigger falls back to an icon" do
    rows = RecordingStudioRootSwitchable::RootSwitch::MenuRows.build(
      entries: [{id: "spark", label: "🚀"}],
      selected: {id: "spark", label: "🚀"},
      form_action: "/switch",
      return_to: "/placements",
      options: menu_options
    )

    render_inline(
      RecordingStudioRootSwitchable::RootSwitch::DropdownComponent.new(
        menu_rows: rows,
        compact: :always,
        style: :ghost,
        size: :sm
      )
    )
    trigger = trigger_element

    assert_equal "🚀", trigger["aria-label"]
    assert trigger.at_css("svg path[d*='M2.25 21h19.5m-18-18v18']")
  end

  test "invalid compact raises" do
    error = assert_raises(ArgumentError) { dropdown(compact: :phone) }

    assert_match(/Invalid compact: :phone/, error.message)
  end

  test "button chrome keeps the caller style and the round icon-only size" do
    render_inline(dropdown(compact: :below_md, compact_chrome: :button, size: :md, style: :default))
    trigger = trigger_element
    badge = compact_avatar(trigger)

    assert_equal "Studio Workspace", trigger["aria-label"]
    assert_equal "Studio Workspace", trigger["title"]
    assert_equal "default", trigger["data-fp-style"]
    assert_includes trigger["class"].to_s, "fp-button-raised"
    assert_includes trigger["class"].to_s, "rounded-[var(--button-round-border-radius)]"
    assert_includes trigger["class"].to_s, "max-md:h-[var(--button-round-size-md)]"
    assert_includes trigger["class"].to_s, "max-md:w-[var(--button-round-size-md)]"
    assert_equal "SW", trigger.at_css(".fp-button__leading").text.strip
    assert_includes avatar_size_classes(badge), "h-10"
    assert_includes avatar_size_classes(badge), "w-10"
    refute_includes rendered_content, "rs-root-switch"
    assert trigger.at_css("[data-flat-pack--button-dropdown-target='chevron']")
    assert_includes trigger["class"].to_s, "border"
  end

  test "button chrome derives badge size from size and badge_size wins" do
    render_inline(dropdown(compact: :always, compact_chrome: :button, size: :md, style: :default))

    assert_includes avatar_size_classes(compact_avatar(trigger_element)), "h-10"

    render_inline(
      dropdown(compact: :always, compact_chrome: :button, size: :md, style: :default, badge_size: :xs)
    )

    assert_includes avatar_size_classes(compact_avatar(trigger_element)), "h-6"
    refute_includes avatar_size_classes(compact_avatar(trigger_element)), "h-10"
  end

  test "bare chrome uses the quiet ghost style even when the caller passed another style" do
    render_inline(dropdown(compact: :below_md, compact_chrome: :bare, style: :primary))
    trigger = trigger_element

    assert_equal "ghost", trigger["data-fp-style"]
    assert_includes trigger["class"].to_s, "fp-button-flat"
    assert_includes trigger["class"].to_s, "rounded-[var(--button-round-border-radius)]"
    assert_includes avatar_size_classes(compact_avatar(trigger)), "h-8"
    refute_includes rendered_content, "rs-root-switch"
  end

  test "button chrome keeps the truncated name beside the avatar from md up" do
    render_inline(dropdown(compact: :below_md, compact_chrome: :button, size: :md, style: :default))
    trigger = trigger_element
    name = trigger.at_css("span[class*='max-w-[9rem]']")

    assert_equal "Studio Workspace", name.text.strip
    assert_equal "SW", trigger.at_css(".fp-button__leading").text.strip
    assert trigger.at_css("[data-flat-pack--button-dropdown-target='chevron']")
    assert_includes name.parent["class"].to_s, "max-md:sr-only"
  end

  test "invalid compact_chrome raises" do
    error = assert_raises(ArgumentError) { dropdown(compact: :always, compact_chrome: :ghost) }

    assert_match(/Invalid compact_chrome: :ghost/, error.message)
  end

  private

  def trigger_element
    Nokogiri::HTML5.fragment(rendered_content).at_css("[data-flat-pack--button-dropdown-target='trigger']")
  end

  def dropdown(compact:, compact_chrome: nil, badge_size: nil, style: :ghost, size: :sm)
    RecordingStudioRootSwitchable::RootSwitch::DropdownComponent.new(
      menu_rows: selected_rows,
      compact: compact,
      compact_chrome: compact_chrome,
      badge_size: badge_size,
      style: style,
      size: size
    )
  end

  def avatar_size_classes(node)
    node["class"].to_s.split
  end

  def compact_avatar(root)
    root.at_css("span[class*='aspect-square']")
  end

  def chevron_slot(root)
    root.at_css("[data-flat-pack--button-dropdown-target='chevron']").parent
  end

  def selected_rows
    RecordingStudioRootSwitchable::RootSwitch::MenuRows.build(
      entries: [
        {id: "studio", label: "Studio Workspace"},
        {id: "alpha", label: "Client Alpha"}
      ],
      selected: {id: "studio", label: "Studio Workspace"},
      form_action: "/switch",
      return_to: "/placements",
      options: menu_options
    )
  end

  def menu_options
    RecordingStudioRootSwitchable::RootSwitch::MenuRows::Options.new(
      none_selected_label: I18n.t("recording_studio.root_switchable.dropdown.none_selected"),
      new_root_path: nil,
      new_root_label: nil,
      new_root_icon: nil
    )
  end
end
