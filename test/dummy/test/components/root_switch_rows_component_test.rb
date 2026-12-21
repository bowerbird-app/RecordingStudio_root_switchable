# frozen_string_literal: true

require "test_helper"

class RootSwitchRowsComponentTest < ViewComponent::TestCase
  test "switch rows submit patch with the workspace and the return path" do
    render_inline(rows_for(build_rows))

    alpha = form_for("alpha")
    beta = form_for("beta")

    assert_equal "/recording_studio_root_switchable/v1/root_switch?scope=all_roots", alpha["action"]
    assert_equal "post", alpha["method"]
    assert_equal "contents", alpha["class"]
    assert_equal "true", alpha["data-turbo"]
    assert_equal "patch", alpha.at_css("input[name='_method']")["value"]
    assert_equal "alpha", alpha.at_css("input[name='root_switch[root_recording_id]']")["value"]
    assert_equal "/placements", alpha.at_css("input[name='root_switch[return_to]']")["value"]
    assert_equal "Client Alpha", alpha.at_css("button[type='submit'][role='menuitem'] span.flex-1").text.strip
    assert_equal "clear", alpha.at_css("button[type='submit'][role='menuitem']")["data-fp-page-transition"]
    assert_equal "clear", beta.at_css("button[type='submit'][role='menuitem']")["data-fp-page-transition"]
    assert_equal "beta", beta.at_css("input[name='root_switch[root_recording_id]']")["value"]
    assert_nil fragment.at_css("input[name='root_switch[root_recording_id]'][value='studio']")
    assert_nil fragment.at_css("[role='separator']")
  end

  test "a switch row omits return_to when the menu has none" do
    render_inline(rows_for(build_rows(return_to: nil)))

    form = form_for("alpha")

    assert_equal "alpha", form.at_css("input[name='root_switch[root_recording_id]']")["value"]
    assert_nil form.at_css("input[name='root_switch[return_to]']")
  end

  test "a divider sits between switch rows and a new-root link" do
    render_inline(rows_for(build_rows(
      new_root_path: "/workspaces/new",
      new_root_label: "New workspace",
      new_root_icon: "plus"
    )))

    separator = fragment.at_css("[role='separator']")
    link = fragment.at_css("a[role='menuitem'][href='/workspaces/new']")

    assert_includes separator["class"].split, "h-px"
    refute_includes separator["class"].split, "border-t"
    assert_includes link.text, "New workspace"
    assert link.at_css("svg path[d*='M12 4.5v15m7.5-7.5h-15']")
    assert_equal "true", link["data-flat-pack-dropdown-item"]
    assert_nil link["data-fp-page-transition"]
    assert_equal "clear", form_for("alpha").at_css("button[type='submit']")["data-fp-page-transition"]
  end

  test "a blank new-root icon draws the label without an icon" do
    render_inline(rows_for(build_rows(
      new_root_path: "/workspaces/new",
      new_root_label: "New workspace",
      new_root_icon: ""
    )))

    link = fragment.at_css("a[role='menuitem'][href='/workspaces/new']")

    assert_includes link.text, "New workspace"
    assert_nil link.at_css("svg")
  end

  test "a lone new-root link has no divider" do
    render_inline(rows_for(build_rows(
      entries: [{id: "studio", label: "Studio"}],
      selected: {id: "studio", label: "Studio"},
      new_root_path: "/workspaces/new",
      new_root_label: "New workspace",
      new_root_icon: nil
    )))

    assert fragment.at_css("a[role='menuitem'][href='/workspaces/new']")
    assert_nil fragment.at_css("[role='separator']")
    assert_nil fragment.at_css("form")
  end

  test "several types keep the modal button and the noscript picker" do
    render_inline(rows_for(build_rows(offer: modal_offer)))

    button = fragment.at_css("button.rs-new-root-button")
    noscript = rendered_content[/<noscript>.*?<\/noscript>/m]

    assert_equal "button", button["type"]
    assert_equal "menuitem", button["role"]
    assert_equal "recording-studio-new-root-studio", button["data-modal-id"]
    assert_equal "true", button["data-flat-pack-dropdown-item"]
    assert_nil button["data-fp-page-transition"]
    assert_nil button["href"]
    assert_includes button.text, "New…"
    assert button.at_css("svg path[d*='M12 4.5v15m7.5-7.5h-15']")
    assert_includes noscript, ".rs-new-root-button { display: none; }"
    refute_includes noscript, "!important"
    assert_match(
      %r{href="/recording_studio_root_switchable/v1/new_roots\?scope=studio"},
      noscript
    )
    assert_includes noscript, "New…"
    refute_match(/rs-new-root-button/, noscript.sub(".rs-new-root-button { display: none; }", ""))
    assert_includes fragment.at_css("[role='separator']")["class"].split, "h-px"
  end

  test "a disabled offer is a dropdown item with the reason as its description" do
    render_inline(rows_for(build_rows(offer: disabled_offer)))

    row = fragment.at_css("button[role='menuitem'][disabled]")
    reason = fragment.at_css("##{row['aria-describedby']}")

    assert_equal "true", row["data-flat-pack-dropdown-item"]
    assert_nil row["data-fp-page-transition"]
    assert_includes row["class"].split, "cursor-not-allowed"
    assert_includes row.text, "New workspace"
    assert_equal "Not available on this plan.", reason.text.strip
    assert_includes reason["class"], "text-xs"
    assert row.at_css("svg")
    assert_nil fragment.at_css("button.rs-new-root-button")
    assert fragment.at_css("[role='separator']")
  end

  test "the collapsed list renders the same switch form, divider, and new-root link" do
    render_inline(
      RecordingStudioRootSwitchable::RootSwitch::ListComponent.new(
        menu_rows: build_rows(
          new_root_path: "/workspaces/new",
          new_root_label: "New workspace",
          new_root_icon: "plus"
        )
      )
    )

    items = fragment.at_css(".fp-menu-collapse__items")
    form = items.at_css("form[action*='root_switch']")

    assert_includes fragment.at_css(".fp-menu-collapse__label").text, "Studio"
    assert_equal "patch", form.at_css("input[name='_method']")["value"]
    assert_equal "alpha", form.at_css("input[name='root_switch[root_recording_id]']")["value"]
    assert_equal "/placements", form.at_css("input[name='root_switch[return_to]']")["value"]
    switch_button = form.at_css("button[type='submit'][role='menuitem']")
    new_workspace = items.at_css("a[role='menuitem'][href='/workspaces/new']")

    assert_includes switch_button.text, "Client Alpha"
    assert_equal "clear", switch_button["data-fp-page-transition"]
    assert items.at_css("[role='separator']")
    assert new_workspace.at_css("svg")
    assert_nil new_workspace["data-fp-page-transition"]
    assert_nil items.at_css("input[value='studio']")
  end

  private

  def rows_for(menu_rows)
    RecordingStudioRootSwitchable::RootSwitch::RowsComponent.new(menu_rows: menu_rows)
  end

  def fragment
    Nokogiri::HTML5.fragment(rendered_content)
  end

  def form_for(root_id)
    fragment.css("form").find do |form|
      form.at_css("input[name='root_switch[root_recording_id]'][value='#{root_id}']")
    end
  end

  def build_rows(
    entries: nil,
    selected: nil,
    return_to: "/placements",
    new_root_path: nil,
    new_root_label: nil,
    new_root_icon: nil,
    offer: nil
  )
    RecordingStudioRootSwitchable::RootSwitch::MenuRows.build(
      entries: entries || [
        {id: "alpha", label: "Client Alpha"},
        {id: "studio", label: "Studio"},
        {id: "beta", label: "Client Beta"}
      ],
      selected: selected || {id: "studio", label: "Studio"},
      form_action: "/recording_studio_root_switchable/v1/root_switch?scope=all_roots",
      return_to: return_to,
      options: RecordingStudioRootSwitchable::RootSwitch::MenuRows::Options.new(
        none_selected_label: "None selected",
        new_root_path: new_root_path,
        new_root_label: new_root_label,
        new_root_icon: new_root_icon,
        offer: offer
      )
    )
  end

  def modal_offer
    RecordingStudio::RootSwitchable::NewRootOffer.new(
      label: "New…",
      icon: "plus",
      picker_path: "/recording_studio_root_switchable/v1/new_roots?scope=studio",
      modal_id: "recording-studio-new-root-studio"
    )
  end

  def disabled_offer
    RecordingStudio::RootSwitchable::NewRootOffer.new(
      label: "New workspace",
      icon: "plus",
      disabled_reason: "Not available on this plan."
    )
  end
end
