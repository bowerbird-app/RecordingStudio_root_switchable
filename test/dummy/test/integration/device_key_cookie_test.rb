# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class DeviceKeyCookieTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  DEVICE_KEY_COOKIE = "recording_studio_root_switchable_device_key"

  setup do
    Rails.application.load_seed unless User.exists?(email: "admin@admin.com")
    @admin = User.find_by!(email: "admin@admin.com")
  end

  test "anonymous GET of a published page does not set the device key cookie" do
    get "/published"

    assert_response :success
    refute_device_key_cookie_written
  end

  test "anonymous 404 and redirect responses do not set the device key cookie" do
    get "/published/missing"
    assert_response :not_found
    refute_device_key_cookie_written

    get "/published/bounce"
    assert_response :redirect
    refute_device_key_cookie_written

    get "/"
    assert_response :redirect
    refute_device_key_cookie_written
  end

  test "signed-in request sets the device key cookie with the existing attributes" do
    sign_in(@admin)

    get "/"

    assert_response :success
    cookie_header = device_key_set_cookie
    refute_nil cookie_header
    assert_match(/\A#{DEVICE_KEY_COOKIE}=/, cookie_header)
    assert_includes cookie_header, "path=/"
    assert_includes cookie_header, "httponly"
    assert_includes cookie_header, "samesite=lax"
    refute_includes cookie_header, "secure"

    expires_at = Time.httpdate(cookie_header[/expires=([^;]+)/i, 1])
    assert_in_delta 1.year.from_now.to_i, expires_at.to_i, 1.day.to_i
  end

  test "signed-in request reads an existing device key cookie without rewriting it" do
    sign_in(@admin)

    get "/"
    assert_response :success
    first_cookie = cookies[DEVICE_KEY_COOKIE]
    refute_nil first_cookie

    get "/"
    assert_response :success
    refute_device_key_cookie_written
    assert_equal first_cookie, cookies[DEVICE_KEY_COOKIE]
  end

  test "anonymous switch with allow_anonymous_selections sets the cookie and restores the selection" do
    selected_root = root_recording_for("Client Alpha")

    with_anonymous_switch_support do
      patch "/recording_studio_root_switchable/v1/root_switch",
            params: {
              scope: "all_workspaces",
              root_switch: {
                root_recording_id: selected_root.id,
                return_to: "/published"
              }
            }

      assert_redirected_to "/published"
      refute_nil device_key_set_cookie
      refute_nil cookies[DEVICE_KEY_COOKIE]

      selection = RecordingStudio::RootSwitchable::Selection.find_by!(
        actor_id: nil,
        scope_key: "all_workspaces"
      )
      assert_equal selected_root, selection.root_recording
      assert_predicate selection.device_key, :present?

      get "/published", params: { scope: "all_workspaces" }
      assert_response :success
      refute_device_key_cookie_written
      assert_includes response.body, "Client Alpha"
    end
  end

  test "two cookie-less anonymous switchers do not share a rate-limit bucket" do
    alpha = root_recording_for("Client Alpha")
    beta = root_recording_for("Client Beta")
    original_cache = Rails.cache
    original_limit = RecordingStudioRootSwitchable.configuration.switch_rate_limit.dup

    with_anonymous_switch_support do
      Rails.cache = ActiveSupport::Cache::MemoryStore.new
      RecordingStudioRootSwitchable.configuration.switch_rate_limit = { limit: 1, period: 1.minute }

      first = open_session
      second = open_session

      first.patch "/recording_studio_root_switchable/v1/root_switch",
                  params: {
                    scope: "all_workspaces",
                    root_switch: { root_recording_id: alpha.id, return_to: "/published" }
                  }
      second.patch "/recording_studio_root_switchable/v1/root_switch",
                   params: {
                     scope: "all_workspaces",
                     root_switch: { root_recording_id: beta.id, return_to: "/published" }
                   }

      assert_equal 302, first.response.status
      assert_equal 302, second.response.status
      refute_equal first.cookies[DEVICE_KEY_COOKIE], second.cookies[DEVICE_KEY_COOKIE]
    end
  ensure
    Rails.cache = original_cache
    RecordingStudioRootSwitchable.configuration.switch_rate_limit = original_limit
  end

  test "signed-in switch keeps an existing device key cookie" do
    sign_in(@admin)
    selected_root = root_recording_for("Client Alpha")

    get "/"
    assert_response :success
    existing_cookie = cookies[DEVICE_KEY_COOKIE]
    refute_nil existing_cookie

    patch "/recording_studio_root_switchable/v1/root_switch",
          params: {
            scope: "all_workspaces",
            root_switch: {
              root_recording_id: selected_root.id,
              return_to: "/"
            }
          }

    assert_redirected_to "/"
    refute_device_key_cookie_written
    assert_equal existing_cookie, cookies[DEVICE_KEY_COOKIE]

    selection = RecordingStudio::RootSwitchable::Selection.find_by!(
      actor: @admin,
      scope_key: "all_workspaces"
    )
    assert_equal selected_root, selection.root_recording
    assert_predicate selection.device_key, :present?
  end

  test "root switch sets and uses the device key cookie" do
    sign_in(@admin)
    selected_root = root_recording_for("Client Alpha")

    patch "/recording_studio_root_switchable/v1/root_switch",
          params: {
            scope: "all_workspaces",
            root_switch: {
              root_recording_id: selected_root.id,
              return_to: "/"
            }
          }

    assert_redirected_to "/"
    cookie_header = device_key_set_cookie
    refute_nil cookie_header
    device_key = cookies[DEVICE_KEY_COOKIE]
    refute_nil device_key

    selection = RecordingStudio::RootSwitchable::Selection.find_by!(
      actor: @admin,
      scope_key: "all_workspaces"
    )
    assert_equal selected_root, selection.root_recording
    assert_predicate selection.device_key, :present?

    get "/"
    assert_response :success
    refute_device_key_cookie_written
    assert_includes response.body, "Client Alpha"
  end

  private

  def set_cookie_headers
    Array(response.headers["Set-Cookie"]).flat_map { |header| header.to_s.split("\n") }
  end

  def device_key_set_cookie
    set_cookie_headers.find { |header| header.start_with?("#{DEVICE_KEY_COOKIE}=") }
  end

  def refute_device_key_cookie_written
    assert_nil device_key_set_cookie
  end

  def root_recording_for(workspace_name)
    RecordingStudio.root_recording_for(Workspace.find_by!(name: workspace_name))
  end

  def with_anonymous_switch_support
    configuration = RecordingStudioRootSwitchable.configuration
    scope = configuration.scopes.fetch("all_workspaces")
    original_anonymous = configuration.allow_anonymous_selections
    original_authorizer = configuration.mounted_page_authorizer
    original_roots = scope.available_roots
    original_access = scope.access_check

    skip_engine_authentication!
    configuration.allow_anonymous_selections = true
    configuration.mounted_page_authorizer = ->(**) { true }
    configuration.define_singleton_method(:default_mounted_page_authorized?) { |**| true }
    scope.available_roots = lambda do |**|
      Workspace.find_each.filter_map { |workspace| RecordingStudio.root_recording_for(workspace) }
    end
    scope.access_check = ->(**) { true }

    yield
  ensure
    restore_engine_authentication!
    configuration.allow_anonymous_selections = original_anonymous
    configuration.mounted_page_authorizer = original_authorizer
    if configuration.singleton_class.instance_methods(false).include?(:default_mounted_page_authorized?)
      configuration.singleton_class.remove_method(:default_mounted_page_authorized?)
    end
    scope.available_roots = original_roots
    scope.access_check = original_access
  end

  def skip_engine_authentication!
    engine_controllers.each do |controller|
      controller.skip_before_action :authenticate_user!, raise: false
    end
  end

  def restore_engine_authentication!
    engine_controllers.each do |controller|
      next if controller._process_action_callbacks.any? { |callback|
        callback.kind == :before && callback.filter == :authenticate_user!
      }

      controller.before_action :authenticate_user!
    end
  end

  def engine_controllers
    [
      RecordingStudioRootSwitchable::ApplicationController,
      RecordingStudioRootSwitchable::RootSwitchesController
    ]
  end
end
