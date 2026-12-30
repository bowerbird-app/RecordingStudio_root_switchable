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
end
