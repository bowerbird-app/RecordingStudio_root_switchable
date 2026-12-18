# frozen_string_literal: true

require "test_helper"

class RootResolutionAccessTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_seed unless User.exists?(email: "admin@admin.com")
    @admin = User.find_by!(email: "admin@admin.com")
    Current.actor = @admin
    RecordingStudio.enable_capability(:accessible, on: Page)
    configure_scopes
  end

  teardown do
    %w[query_default query_featured query_custom query_teams].each do |key|
      RecordingStudioRootSwitchable.configuration.scopes.delete(key)
    end
    RecordingStudio::RootSwitchable::Current.reset
    Current.reset
  end

  test "access query count stays flat from 1 workspace to 25" do
    small_actor = create_actor("small")
    large_actor = create_actor("large")
    roots = Array.new(25) { |index| create_granted_root(large_actor, "Flat #{index}") }
    grant_root(small_actor, roots.first)
    child_root = create_child_only_root(small_actor, large_actor, "Flat child")

    persist_selection(small_actor, roots.first, "query_default")
    persist_selection(large_actor, roots.first, "query_default")
    persist_selection(small_actor, roots.first, "query_featured")
    persist_selection(large_actor, roots.first, "query_featured")

    default_small = query_count_for(small_actor, "query_default")
    default_large = query_count_for(large_actor, "query_default")
    featured_small = query_count_for(small_actor, "query_featured")
    featured_large = query_count_for(large_actor, "query_featured")

    assert_equal default_small, default_large
    assert_equal featured_small, featured_large
    assert_equal [roots.first.id], available_ids(small_actor, "query_default")
    assert_equal roots.map(&:id).sort, available_ids(large_actor, "query_default").sort
    assert_not_includes available_ids(small_actor, "query_featured"), child_root.id
    assert_not_includes available_ids(large_actor, "query_featured"), child_root.id
  end

  test "a child-only grant cannot resolve that root" do
    actor = create_actor("child")
    granted = create_granted_root(actor, "Visible")
    hidden = create_child_only_root(actor, actor, "Hidden child")
    persist_selection(actor, hidden, "query_default")

    result = resolve(actor, "query_default")

    assert_equal [granted.id], result.available_roots.map(&:id)
    assert_equal granted.id, result.root_recording.id
    assert_equal :default, result.selected_via
    assert_nil RecordingStudio::RootSwitchable::Selection.lookup(
      actor: actor, device_key: "device-1", scope_key: "query_default"
    )
  end

  test "a custom access check still runs once per root" do
    actor = create_actor("hook")
    granted = create_granted_root(actor, "Hooked")
    hidden = create_child_only_root(actor, actor, "Hook child")
    calls = 0
    scope = RecordingStudioRootSwitchable.configuration.scopes.fetch("query_custom")
    scope.access_check = lambda do |recording:, **|
      calls += 1
      recording.id == granted.id
    end

    result = resolve(actor, "query_custom")

    assert_equal 2, calls
    assert_equal [granted.id], result.available_roots.map(&:id)
    assert_not_includes result.available_roots.map(&:id), hidden.id
  end

  test "a repeated resolve in the same request issues no queries" do
    actor = create_actor("repeat")
    root = create_granted_root(actor, "Repeat")
    persist_selection(actor, root, "query_default")
    RecordingStudio::RootSwitchable::Current.reset

    first = resolve(actor, "query_default")
    queries = count_queries { resolve(actor, "query_default") }

    assert_equal 0, queries
    assert_equal root.id, first.root_recording.id
    assert_equal :persisted, first.selected_via
  end

  test "another actor device or scope does not receive the cached resolution" do
    actor = create_actor("primary")
    other = create_actor("other")
    alpha = create_granted_root(actor, "Alpha device")
    beta = create_granted_root(actor, "Beta device")
    grant_root(other, beta)
    team = create_granted_team(actor, "Crew")
    persist_selection(actor, alpha, "query_default", device_key: "device-a")
    persist_selection(actor, beta, "query_default", device_key: "device-b")
    persist_selection(other, beta, "query_default", device_key: "device-a")
    RecordingStudio::RootSwitchable::Current.reset

    first = resolve(actor, "query_default", device_key: "device-a")
    other_actor = resolve(other, "query_default", device_key: "device-a")
    other_device = resolve(actor, "query_default", device_key: "device-b")
    other_scope = resolve(actor, "query_teams", device_key: "device-a")

    assert_equal alpha.id, first.root_recording.id
    assert_equal [beta.id], other_actor.available_roots.map(&:id)
    assert_equal beta.id, other_device.root_recording.id
    assert_equal [team.id], other_scope.available_roots.map(&:id)
  end

  test "switching invalidates the request memo" do
    actor = create_actor("switch")
    alpha = create_granted_root(actor, "Switch alpha")
    beta = create_granted_root(actor, "Switch beta")
    persist_selection(actor, alpha, "query_default")
    RecordingStudio::RootSwitchable::Current.reset
    first = resolve(actor, "query_default")

    switched = RecordingStudio::RootSwitchable.switch_root(
      actor: actor,
      device_key: "device-1",
      root_recording_id: beta.id,
      scope_key: "query_default"
    )
    second = resolve(actor, "query_default")

    assert_equal alpha.id, first.root_recording.id
    assert switched.success?
    assert_equal beta.id, second.root_recording.id
    assert_equal :persisted, second.selected_via
  end

  test "creating a root invalidates the request memo" do
    actor = create_actor("create")
    first_root = create_granted_root(actor, "Before create")
    persist_selection(actor, first_root, "query_default")
    RecordingStudio::RootSwitchable::Current.reset
    before = resolve(actor, "query_default")
    created = create_granted_root(actor, "After create")
    after = resolve(actor, "query_default")

    assert_equal [first_root.id], before.available_roots.map(&:id)
    assert_equal [first_root.id, created.id].sort, after.available_roots.map(&:id).sort
  end

  test "pruning a selection invalidates the request memo" do
    actor = create_actor("prune")
    root = create_granted_root(actor, "Pruned")
    persist_selection(actor, root, "query_default")
    RecordingStudio::RootSwitchable::Current.reset
    before = resolve(actor, "query_default")

    removed = RecordingStudio::RootSwitchable::SelectionCleanup.prune_for_actor_device!(
      actor: actor,
      device_key: "device-1",
      scope_key: "query_default",
      available_root_ids: []
    )
    after = resolve(actor, "query_default")

    assert_equal :persisted, before.selected_via
    assert_equal 1, removed
    assert_nil after.selection
    assert_equal :default, after.selected_via
    assert_equal root.id, after.root_recording.id
  end

  test "a failed root id query fails closed" do
    actor = create_actor("failed")
    create_granted_root(actor, "Still granted")
    with_singleton_method(RecordingStudioAccessible, :authorized_root_recording_ids, ->(**) { raise "batch down" }) do
      result = resolve(actor, "query_default")

      assert_empty result.available_roots
      assert_nil result.root_recording
    end
  end

  test "a custom authorization service keeps per-root checks" do
    actor = create_actor("fallback")
    granted = create_granted_root(actor, "Fallback")
    calls = 0
    original = RecordingStudioAccessible.method(:authorized_root_recording_ids)
    wrapped = lambda do |**kwargs|
      calls += 1
      original.call(**kwargs)
    end

    with_singleton_method(RecordingStudioAccessible, :authorized_root_recording_ids, wrapped) do
      with_singleton_method(RecordingStudioAccessible, :authorized_root_recording_ids_supported?, -> { false }) do
        result = resolve(actor, "query_default")

        assert_equal 0, calls
        assert_equal [granted.id], result.available_roots.map(&:id)
      end
    end
  end

  private

  def configure_scopes
    RecordingStudioRootSwitchable.configure do |config|
      config.scope(:query_default) do |scope|
        scope.switchable_root_types = "Workspace"
      end
      config.scope(:query_featured) do |scope|
        scope.switchable_root_types = "Workspace"
        scope.available_roots = lambda do |actor:, **|
          RecordingStudioAccessible.root_recordings_for(actor: actor, minimum_role: :view)
        end
      end
      config.scope(:query_custom) do |scope|
        scope.switchable_root_types = "Workspace"
        scope.available_roots = lambda do |actor:, **|
          RecordingStudioAccessible.root_recordings_for(actor: actor, minimum_role: :view)
        end
      end
      config.scope(:query_teams) do |scope|
        scope.switchable_root_types = "Team"
      end
    end
  end

  def create_actor(label)
    User.create!(
      email: "#{label}-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      password_confirmation: "Password"
    )
  end

  def create_granted_root(actor, name)
    root = create_workspace_root(name)
    grant_root(actor, root)
    root
  end

  def create_granted_team(actor, name)
    team = Team.create!(name: "#{name} #{SecureRandom.hex(2)}")
    root = RecordingStudio.create_root_recording!(team, actor: @admin)
    owner = RecordingStudioAccessible.bootstrap_owner_access!(recording: root, actor: @admin)
    raise owner.error if owner.failure?

    grant_root(actor, root)
    root
  end

  def create_workspace_root(name)
    workspace = Workspace.create!(name: "#{name} #{SecureRandom.hex(2)}")
    root = RecordingStudio.create_root_recording!(workspace, actor: @admin)
    owner = RecordingStudioAccessible.bootstrap_owner_access!(recording: root, actor: @admin)
    raise owner.error if owner.failure?

    root
  end

  def grant_root(actor, root)
    result = RecordingStudioAccessible.grant_access(
      recording: root,
      actor: actor,
      role: :view,
      manager_actor: @admin
    )
    raise result.error if result.failure?

    root
  end

  def create_child_only_root(actor, also_grant_child_to, name)
    root = create_workspace_root(name)
    root.record(Page, actor: @admin) do |page|
      page.title = "Child #{name}"
      page.body = "Grant sits on the page."
    end
    page_recording = root.recordings_query(type: Page).order(:id).last
    [actor, also_grant_child_to].uniq.each do |grantee|
      result = RecordingStudioAccessible.grant_access(
        recording: page_recording,
        actor: grantee,
        role: :view,
        manager_actor: @admin
      )
      raise result.error if result.failure?
    end
    root
  end

  def persist_selection(actor, root, scope_key, device_key: "device-1")
    RecordingStudio::RootSwitchable::Selection.upsert_for(
      actor: actor,
      device_key: device_key,
      scope_key: scope_key,
      root_recording: root
    )
  end

  def resolve(actor, scope_key, device_key: "device-1")
    RecordingStudio::RootSwitchable.resolve_current_root(
      actor: actor,
      device_key: device_key,
      scope_key: scope_key
    )
  end

  def available_ids(actor, scope_key)
    RecordingStudio::RootSwitchable::Current.reset
    resolve(actor, scope_key).available_roots.map(&:id)
  end

  def query_count_for(actor, scope_key)
    RecordingStudio::RootSwitchable::Current.reset
    resolve(actor, scope_key)
    RecordingStudio::RootSwitchable::Current.reset
    count_queries { resolve(actor, scope_key) }
  end

  def count_queries
    count = 0
    callback = lambda do |_name, _start, _finish, _id, payload|
      next if payload[:name] == "SCHEMA" || payload[:name] == "TRANSACTION"
      next if payload[:cached]

      count += 1
    end
    ActiveRecord::Base.uncached do
      ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { yield }
    end
    count
  end

  def with_singleton_method(object, name, implementation)
    singleton = object.singleton_class
    existed = object.respond_to?(name)
    original = object.method(name) if existed
    singleton.define_method(name, implementation)
    yield
  ensure
    if existed
      singleton.define_method(name, original)
    elsif singleton.method_defined?(name)
      singleton.remove_method(name)
    end
  end
end
