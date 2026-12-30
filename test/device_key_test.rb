# frozen_string_literal: true

require "test_helper"

class DeviceKeyTest < Minitest::Test
  FakeEncryptedCookies = Struct.new(:store) do
    def [](key)
      store[key]
    end

    def []=(key, value)
      store[key] = value.fetch(:value)
    end
  end

  FakeCookies = Struct.new(:encrypted)
  PrivateCookieController = Struct.new(:cookie_store) do
    private

    def cookies
      cookie_store
    end
  end

  def setup
    RecordingStudio::RootSwitchable::Current.reset
  end

  def teardown
    RecordingStudio::RootSwitchable::Current.reset
  end

  def test_read_returns_existing_cookie_backed_device_key_without_writing
    store = { recording_studio_root_switchable_device_key: "device-1" }
    cookies = FakeCookies.new(FakeEncryptedCookies.new(store))

    device_key = RecordingStudio::RootSwitchable::DeviceKey.read(controller: nil, cookies: cookies)

    assert_equal "device-1", device_key
    assert_equal({ recording_studio_root_switchable_device_key: "device-1" }, store)
  end

  def test_read_returns_nil_when_cookie_is_missing_without_writing
    store = {}
    cookies = FakeCookies.new(FakeEncryptedCookies.new(store))

    device_key = RecordingStudio::RootSwitchable::DeviceKey.read(controller: nil, cookies: cookies)

    assert_nil device_key
    assert_empty store
  end

  def test_resolve_reads_without_writing_when_persist_is_false
    store = {}
    cookies = FakeCookies.new(FakeEncryptedCookies.new(store))

    device_key = RecordingStudio::RootSwitchable::DeviceKey.resolve(
      controller: nil,
      cookies: cookies,
      persist: false
    )

    assert_nil device_key
    assert_empty store
  end

  def test_resolve_persists_when_persist_is_true
    cookies = FakeCookies.new(FakeEncryptedCookies.new({}))

    SecureRandom.stub(:uuid, "resolved-device-key") do
      device_key = RecordingStudio::RootSwitchable::DeviceKey.resolve(
        controller: nil,
        cookies: cookies,
        persist: true
      )

      assert_equal "resolved-device-key", device_key
      assert_equal "resolved-device-key", cookies.encrypted[:recording_studio_root_switchable_device_key]
    end
  end

  def test_fetch_reuses_existing_cookie_backed_device_key
    cookies = FakeCookies.new(FakeEncryptedCookies.new({ recording_studio_root_switchable_device_key: "device-1" }))

    device_key = RecordingStudio::RootSwitchable::DeviceKey.fetch(controller: nil, cookies: cookies)

    assert_equal "device-1", device_key
  end

  def test_fetch_generates_and_persists_device_key
    cookies = FakeCookies.new(FakeEncryptedCookies.new({}))

    SecureRandom.stub(:uuid, "generated-device-key") do
      device_key = RecordingStudio::RootSwitchable::DeviceKey.fetch(controller: nil, cookies: cookies)

      assert_equal "generated-device-key", device_key
      assert_equal "generated-device-key", cookies.encrypted[:recording_studio_root_switchable_device_key]
    end
  end

  def test_fetch_supports_controller_with_private_cookies_method
    cookies = FakeCookies.new(FakeEncryptedCookies.new({ recording_studio_root_switchable_device_key: "device-2" }))
    controller = PrivateCookieController.new(cookies)

    device_key = RecordingStudio::RootSwitchable::DeviceKey.fetch(controller: controller)

    assert_equal "device-2", device_key
  end

  def test_fetch_raises_when_cookies_are_unavailable
    assert_raises(RecordingStudio::RootSwitchable::DeviceKey::Unavailable) do
      RecordingStudio::RootSwitchable::DeviceKey.fetch(controller: nil, cookies: nil)
    end
  end

  def test_read_raises_when_cookies_are_unavailable
    assert_raises(RecordingStudio::RootSwitchable::DeviceKey::Unavailable) do
      RecordingStudio::RootSwitchable::DeviceKey.read(controller: nil, cookies: nil)
    end
  end
end
