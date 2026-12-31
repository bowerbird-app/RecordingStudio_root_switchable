# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class RootSwitchDemoTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    Rails.application.load_seed unless User.exists?(email: "admin@admin.com")
    @admin = User.find_by!(email: "admin@admin.com")
  end

  test "seeded grants use Accessible string roles through public services" do
    studio = root_recording_for("Studio Workspace")

    assert_equal "admin", RecordingStudioAccessible.role_for(actor: @admin, recording: studio).to_s
    assert RecordingStudioAccessible.authorized?(actor: @admin, recording: studio, role: :admin)
    assert_includes RecordingStudioAccessible.root_recordings_for(actor: @admin, minimum_role: :view), studio

    access = RecordingStudio::Access.find_by!(actor: @admin, role: "admin")
    assert_kind_of String, access.role
    assert_raises(ActiveRecord::ReadOnlyRecord) { access.update!(role: "view") }
  end

  test "viewer can open the switch page and only sees Accessible workspaces" do
    viewer = User.find_by!(email: "viewer@admin.com")
    sign_in(viewer)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces" }

    assert_response :success
    assert_includes response.body, "Studio Workspace"
    assert_includes response.body, "Client Alpha"
    refute_includes response.body, "Client Beta"
    refute_includes response.body, "Hidden Workspace"
  end

  test "signed-in actor without Accessible grants sees the empty switcher" do
    stranger = User.create!(
      email: "stranger@admin.com",
      password: "Password",
      password_confirmation: "Password"
    )
    sign_in(stranger)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces" }

    assert_response :success
    assert_includes response.body, "Nothing to switch"
    refute_includes response.body, "Studio Workspace"
    refute_includes response.body, "Client Alpha"
  end

  test "inaccessible current root is dropped before the switcher gate" do
    viewer = User.find_by!(email: "viewer@admin.com")
    sign_in(viewer)
    alpha = root_recording_for("Client Alpha")
    hidden = root_recording_for("Hidden Workspace")
    browser = {
      "HTTP_USER_AGENT" => "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36"
    }

    patch "/recording_studio_root_switchable/v1/root_switch",
          params: {
            scope: "all_workspaces",
            root_switch: { root_recording_id: alpha.id, return_to: "/" }
          },
          headers: browser

    assert_redirected_to "/"
    selection = RecordingStudio::RootSwitchable::Selection.find_by!(
      actor: viewer,
      scope_key: "all_workspaces"
    )
    selection.update_columns(root_recording_id: hidden.id)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces" },
        headers: browser

    assert_response :success
    assert_nil RecordingStudio::RootSwitchable::Selection.find_by(id: selection.id)
    assert_includes response.body, "Studio Workspace"
    assert_includes response.body, "Client Alpha"
    refute_includes response.body, "Hidden Workspace"
    refute_includes response.body, "Client Beta"
  end

  test "host mounted_page_authorizer can still forbid the switcher" do
    sign_in(@admin)
    original_authorizer = RecordingStudioRootSwitchable.configuration.mounted_page_authorizer
    RecordingStudioRootSwitchable.configuration.mounted_page_authorizer = ->(**) { false }

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces" }

    assert_response :forbidden
  ensure
    RecordingStudioRootSwitchable.configuration.mounted_page_authorizer = original_authorizer
  end

  test "root switch page renders for seeded admin" do
    sign_in(@admin)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces" },
        headers: {
          "HTTP_USER_AGENT" => "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36"
        }

    assert_response :success
    assert_includes response.body, "<title>Switch</title>"
    assert_includes response.body, 'data-recording-studio-default-layout="true"'
    assert_equal 1, response.body.scan(/<h1\b/).size
    assert_includes response.body, "Switch"
    assert_includes response.body, "Current"
    assert_includes response.body, "Studio Workspace"
    assert_includes response.body, "Client Alpha"
    assert_operator response.body.index("Studio Workspace"), :<, response.body.index("Client Alpha")
    refute_includes response.body, "max-w-3xl"
    assert_switch_page_uses_wide_two_column_grid(response.body)
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace']", text: "New workspace", minimum: 1
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace'] svg path[d*='M12 4.5v15m7.5-7.5h-15']", minimum: 1
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace'][data-fp-page-transition]", count: 0
    assert_select "form[action*='root_switch'][data-fp-page-transition='clear']", minimum: 1
    assert_flatpack_switch_page(response.body)
  end

  test "switch page close uses a safe return_to as the PageNav close href" do
    sign_in(@admin)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces", return_to: "/placements" }

    assert_response :success
    assert_select "nav.flat-pack-page-nav button[aria-label='Go back']", count: 0
    assert_select "nav.flat-pack-page-nav a[aria-label='Close'][href='/placements']", minimum: 1
  end

  test "client scope omits the new workspace action" do
    sign_in(@admin)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "client_workspaces" }

    assert_response :success
    refute_includes response.body, "/workspaces/new"
  end

  test "new workspace page is the host create form" do
    sign_in(@admin)

    get "/workspaces/new", params: { return_to: "/placements" }

    assert_response :success
    assert_select "h1", text: "New workspace"
    assert_includes response.body, "does not persist a workspace"
    assert_select "a[href='/placements']"
  end

  test "dropdown stays enabled when one workspace can create another" do
    sign_in(@admin)
    scope = RecordingStudioRootSwitchable.configuration.scopes.fetch("all_roots")
    original_available_roots = scope.available_roots
    scope.available_roots = ->(**) { [ root_recording_for("Studio Workspace") ] }

    get "/"

    assert_response :success
    assert_select "a[role='menuitem'][href*='/workspaces/new']", text: /New workspace/, minimum: 1
    assert_select "a[role='menuitem'][href*='/workspaces/new'] svg path[d*='M12 4.5v15m7.5-7.5h-15']", minimum: 1
    assert_select "button[disabled]", count: 0
  ensure
    scope.available_roots = original_available_roots if scope
  end

  test "placements list uses the default plus icon" do
    sign_in(@admin)

    get "/placements"

    assert_response :success
    assert_select(
      "#root-switch-host-menu .fp-menu-collapse__items a[href*='/workspaces/new'] " \
      "svg path[d*='M12 4.5v15m7.5-7.5h-15']",
      minimum: 1
    )
    assert_select(
      "#root-switch-host-menu .fp-menu-collapse__items a[href*='/workspaces/new'][data-fp-page-transition]",
      count: 0
    )
  end

  test "switch page uses a configured new root icon" do
    sign_in(@admin)
    scope = RecordingStudioRootSwitchable.configuration.scopes.fetch("all_workspaces")
    original_icon = scope.new_root_icon
    scope.new_root_icon = "folder"

    get "/recording_studio_root_switchable/v1/root_switch", params: { scope: "all_workspaces" }

    assert_response :success
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace'] svg path[d*='M2.25 12.75V12A2.25']", minimum: 1
  ensure
    scope.new_root_icon = original_icon if scope
  end

  test "switch page uses a callable new root icon" do
    sign_in(@admin)
    scope = RecordingStudioRootSwitchable.configuration.scopes.fetch("all_workspaces")
    original_icon = scope.new_root_icon
    scope.new_root_icon = ->(**) { "sparkles" }

    get "/recording_studio_root_switchable/v1/root_switch", params: { scope: "all_workspaces" }

    assert_response :success
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace'] svg path[d*='M9.813 15.904']", minimum: 1
  ensure
    scope.new_root_icon = original_icon if scope
  end

  test "switch page omits the icon when new_root_icon is false" do
    sign_in(@admin)
    scope = RecordingStudioRootSwitchable.configuration.scopes.fetch("all_workspaces")
    original_icon = scope.new_root_icon
    scope.new_root_icon = false

    get "/recording_studio_root_switchable/v1/root_switch", params: { scope: "all_workspaces" }

    assert_response :success
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace']", text: "New workspace", minimum: 1
    assert_select "a[href*='/v1/new_root'][href*='type=Workspace'] svg", count: 0
  ensure
    scope.new_root_icon = original_icon if scope
  end

  test "root switch empty state renders configured English copy" do
    sign_in(@admin)
    scope = RecordingStudioRootSwitchable.configuration.scopes.fetch("all_workspaces")
    original_available_roots = scope.available_roots
    scope.available_roots = ->(**) { [] }

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_workspaces" }

    assert_response :success
    assert_includes response.body, "Switch"
    assert_includes response.body, "Nothing to switch"
    assert_includes response.body, "There are no options available right now."
  ensure
    scope.available_roots = original_available_roots if scope
  end

  test "dummy app sidebar layout defaults to the rounded FlatPack theme" do
    sign_in(@admin)

    get "/"

    assert_response :success
    assert_match(/<html[^>]*data-theme="rounded"/, response.body)
    assert_includes response.body, "Switch"
    refute_includes response.body, "Change"
    refute_includes response.body, "Pages in the current root"
    refute_includes response.body, "Each workspace root now has its own seeded pages so switching roots changes the content shown here."
  end

  test "root switch update persists the selected accessible root" do
    sign_in(@admin)
    selected_root = root_recording_for("Client Alpha")
    existing_selection_ids = RecordingStudio::RootSwitchable::Selection.ids

    assert_difference -> { RecordingStudio::RootSwitchable::Selection.count }, 1 do
      patch "/recording_studio_root_switchable/v1/root_switch",
            params: {
              scope: "all_workspaces",
              root_switch: {
                root_recording_id: selected_root.id,
                return_to: "/"
              }
            },
            headers: {
              "HTTP_USER_AGENT" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Safari/605.1.15"
            }
    end

    assert_redirected_to "/"
    selection = RecordingStudio::RootSwitchable::Selection
                .where(actor: @admin, scope_key: "all_workspaces")
                .where.not(id: existing_selection_ids)
                .first!
    assert_equal selected_root, selection.root_recording
    assert_predicate selection.device_key, :present?
    assert_equal "Safari", selection.device_browser
    assert_nil selection.user_agent
  end

  test "root switch update rejects non-root recordings" do
    sign_in(@admin)
    page_recording = root_recording_for("Studio Workspace").recordings_query(type: Page).first

    assert_no_difference -> { RecordingStudio::RootSwitchable::Selection.count } do
      patch "/recording_studio_root_switchable/v1/root_switch",
            params: {
              scope: "all_workspaces",
              root_switch: {
                root_recording_id: page_recording.id
              }
            }
    end

    assert_response :unprocessable_entity
    assert_includes response.body, "Selected root is not available for this scope."
  end

  test "shared roots never appear in the switcher and cannot be selected" do
    sign_in(@admin)
    message_root = MessageRoot.find_by!(name: "Studio Messages")
    shared_root_recording = RecordingStudio.root_recording_for(message_root)

    assert RecordingStudio.shared_root?(shared_root_recording)

    get "/recording_studio_root_switchable/v1/root_switch",
        params: { scope: "all_roots" }

    assert_response :success
    assert_includes response.body, "Studio Workspace"
    refute_includes response.body, "Studio Messages"

    get "/"
    assert_response :success
    assert_includes response.body, "Studio Messages"
    assert_includes response.body, "Shared roots are never switchable."

    assert_no_difference -> { RecordingStudio::RootSwitchable::Selection.count } do
      patch "/recording_studio_root_switchable/v1/root_switch",
            params: {
              scope: "all_roots",
              root_switch: {
                root_recording_id: shared_root_recording.id
              }
            }
    end

    assert_response :unprocessable_entity
    assert_includes response.body, "Selected root is not available for this scope."
  end

  test "mounted Accessible pages allow the Studio Workspace admin" do
    sign_in(@admin)

    get "/recording_studio_accessible"

    assert_response :success

    sign_in(User.find_by!(email: "viewer@admin.com"))

    get "/recording_studio_accessible"

    assert_response :redirect
    assert_redirected_to "/"
  end

  test "access management follows Accessible admin role, not the seeded admin email" do
    studio = root_recording_for("Studio Workspace")
    viewer = User.find_by!(email: "viewer@admin.com")
    authorizer = RecordingStudioAccessible.configuration.access_management_authorizer

    assert authorizer.call(actor: @admin, recording: studio)
    refute authorizer.call(actor: viewer, recording: studio)
    refute authorizer.call(actor: @admin, recording: nil)
  end

  private

  # The default layout reads content_for :page_width. Close, the title, and
  # the list share that Flatpack page. The list is the only grid item.
  def assert_switch_page_uses_wide_two_column_grid(body)
    document = Nokogiri::HTML(body)
    page = document.at_css('[data-fp-page-layout-width="wide"]')
    assert page, "expected the switch page to use Flatpack page width wide"

    assert page.at_css(".fp-page-layout-top-nav-column nav.flat-pack-page-nav a[aria-label='Close']")
    assert page.at_css(".fp-layout-column h1")
    assert page.at_css(".fp-page-layout-top-nav-column a, .fp-page-layout-top-nav-column button")

    grid = page.at_css(".fp-page-layout-main .grid")
    assert grid
    classes = grid["class"].split
    assert_includes classes, "grid-cols-1"
    assert_includes classes, "md:grid-cols-2"
    assert_includes classes, "items-start"

    items = grid.css("> .fp-grid__item")
    assert_equal 1, items.size
    assert items.first.at_css(".fp-card"), "expected the root list card in column 1"
  end

  # Card fill is background:/border:/shadow:, not style:. PageNav close is
  # Spec with_close when return_anchor_url is present.
  def assert_flatpack_switch_page(body)
    assert_equal "0.5.42", FlatPack::VERSION

    assert_select "nav.flat-pack-page-nav button[aria-label='Go back']", count: 0
    assert_select "nav.flat-pack-page-nav a[aria-label='Close'][href='/']", minimum: 1

    cards = Nokogiri::HTML(body).css(".fp-card[data-background='default']")
    assert_equal 1, cards.size
    classes = cards.first["class"].split

    assert_includes classes, "[background:var(--card-background-default)]"
    assert_includes classes, "border"
    assert_includes classes, "border-[var(--card-border-color)]"
    assert_includes classes, "shadow-none"
    assert_includes classes, "w-full"
    refute_includes classes, "shadow-[var(--card-shadow)]"
    refute_includes classes, "border-solid"
  end

  def root_recording_for(workspace_name)
    RecordingStudio.root_recording_for(Workspace.find_by!(name: workspace_name))
  end
end
