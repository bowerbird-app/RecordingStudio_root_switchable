# frozen_string_literal: true

require "test_helper"

class ScopeDefinitionTest < Minitest::Test
  RootRecord = Struct.new(:id, :recordable, :recordable_type, keyword_init: true)
  Recordable = Struct.new(:id, keyword_init: true)
  Workspace = Class.new

  def test_defaults_fail_closed_without_explicit_access_callbacks
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)

    assert_empty scope.available_roots_for(actor: Object.new)
    refute scope.allowed?(actor: Object.new, recording: Object.new)
    assert scope.default_access_check?
  end

  def test_replacing_access_check_is_not_the_default
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    scope.access_check = ->(**) { true }

    refute scope.default_access_check?
  end

  def test_default_validity_uses_recording_studio_root_recording_api
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    declared_root = RootRecord.new(id: "root", recordable: Object.new, recordable_type: "Workspace")
    child_recording = RootRecord.new(id: "child", recordable: Object.new, recordable_type: "Page")

    with_recording_studio_method(:root_recording?, ->(recording) { recording.id == "root" }) do
      assert scope.valid?(recording: declared_root)
      refute scope.valid?(recording: child_recording)
    end
  end

  def test_available_roots_deduplicates_normalized_candidates
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    root = RootRecord.new(id: "root", recordable: Object.new, recordable_type: "Workspace")
    scope.available_roots = ->(**) { [root, root] }

    assert_equal [root], scope.available_roots_for(actor: Object.new)
  end

  def test_available_roots_are_unfiltered_when_switchable_root_types_are_blank
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    workspace_root = RootRecord.new(id: "workspace", recordable: Object.new, recordable_type: "Workspace")
    message_root = RootRecord.new(id: "message", recordable: Object.new, recordable_type: "MessageRoot")
    company_root = RootRecord.new(id: "company", recordable: Object.new, recordable_type: "Company")
    scope.available_roots = ->(**) { [workspace_root, message_root, company_root] }

    scope.switchable_root_types = nil
    assert_equal [workspace_root, message_root, company_root], scope.available_roots_for(actor: Object.new)

    scope.switchable_root_types = ["", nil, " "]
    assert_equal [workspace_root, message_root, company_root], scope.available_roots_for(actor: Object.new)
  end

  def test_switchable_root_types_normalize_strings_symbols_classes_and_arrays
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    scope.switchable_root_types = ["Workspace", :Page, :workspace, Workspace, ["", nil, :Project]]

    assert_equal ["Workspace", "Page", "workspace", Workspace.name, "Project"], scope.switchable_root_types
  end

  def test_available_roots_filter_prefers_recording_recordable_type
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    recordable = Workspace.new
    message_root = RootRecord.new(
      id: "message",
      recordable: recordable,
      recordable_type: "RecordingStudioMessages::MessageRoot"
    )
    company_root = RootRecord.new(id: "company", recordable: recordable, recordable_type: "Company")
    workspace_root = RootRecord.new(id: "workspace", recordable: recordable, recordable_type: Workspace.name)
    scope.available_roots = ->(**) { [message_root, workspace_root, company_root] }
    scope.switchable_root_types = Workspace

    assert_equal [workspace_root], scope.available_roots_for(actor: Object.new)
  end

  def test_available_roots_filter_allows_multiple_recordable_types
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    workspace_root = RootRecord.new(id: "workspace", recordable: Object.new, recordable_type: "Workspace")
    message_root = RootRecord.new(
      id: "message",
      recordable: Object.new,
      recordable_type: "RecordingStudioMessages::MessageRoot"
    )
    company_root = RootRecord.new(id: "company", recordable: Object.new, recordable_type: "Company")
    scope.available_roots = ->(**) { [workspace_root, message_root, company_root] }
    scope.switchable_root_types = %w[Workspace Company]

    assert_equal [workspace_root, company_root], scope.available_roots_for(actor: Object.new)
  end

  def test_available_roots_filter_falls_back_to_recordable_class_name
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    root = RootRecord.new(id: "workspace", recordable: Workspace.new, recordable_type: nil)
    scope.available_roots = ->(**) { [root] }
    scope.switchable_root_types = Workspace

    assert_equal [root], scope.available_roots_for(actor: Object.new)
  end

  def test_available_roots_exclude_shared_roots_even_when_types_allow_them
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    workspace_root = RootRecord.new(id: "workspace", recordable: Object.new, recordable_type: "Workspace")
    shared_root = RootRecord.new(id: "shared", recordable: Object.new, recordable_type: "MessageRoot")
    scope.available_roots = ->(**) { [workspace_root, shared_root] }
    scope.switchable_root_types = %w[Workspace MessageRoot]

    with_recording_studio_method(:shared_root?, ->(recording) { recording.id == "shared" }) do
      assert_equal [workspace_root], scope.available_roots_for(actor: Object.new)
    end
  end

  def test_default_root_rejects_shared_roots
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    shared_root = RootRecord.new(id: "shared", recordable: Object.new, recordable_type: "MessageRoot")
    scope.default_root = ->(**) { shared_root }
    scope.switchable_root_types = "MessageRoot"

    with_recording_studio_method(:shared_root?, ->(recording) { recording.id == "shared" }) do
      assert_nil scope.default_root_for(actor: Object.new, roots: [shared_root])
    end
  end

  def test_default_validity_rejects_shared_roots
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    shared_root = RootRecord.new(id: "shared", recordable: Object.new, recordable_type: "MessageRoot")

    with_recording_studio_method(:root_recording?, ->(_) { true }) do
      with_recording_studio_method(:shared_root?, ->(recording) { recording.id == "shared" }) do
        refute scope.valid?(recording: shared_root)
      end
    end
  end

  def test_recordable_candidate_normalization_requires_root_allowed_existing_recording
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    recordable = Recordable.new(id: "workspace-1")
    root = RootRecord.new(id: "root", recordable: recordable, recordable_type: "Workspace")
    expected_recordable = recordable
    relation = Object.new
    relation.define_singleton_method(:where) do |recordable:|
      recordable == expected_recordable ? [root] : []
    end

    scope.available_roots = ->(**) { [recordable] }

    with_recording_studio_method(:root_allowed?, ->(candidate) { candidate == recordable }) do
      with_recording_studio_method(:root_recording?, ->(recording) { recording == root }) do
        with_recording_unscoped(relation) do
          assert_equal [root], scope.available_roots_for(actor: Object.new)
        end
      end
    end
  end

  def test_recordable_candidate_normalization_rejects_non_root_allowed_types
    scope = RecordingStudio::RootSwitchable::ScopeDefinition.new(:roots)
    recordable = Recordable.new(id: "page-1")
    scope.available_roots = ->(**) { [recordable] }

    with_recording_studio_method(:root_allowed?, ->(_) { false }) do
      assert_empty scope.available_roots_for(actor: Object.new)
    end
  end

  private

  def with_recording_studio_method(name, implementation)
    singleton = RecordingStudio.singleton_class
    existed = RecordingStudio.respond_to?(name)
    original = RecordingStudio.method(name) if existed

    singleton.define_method(name, implementation)
    yield
  ensure
    if existed
      singleton.define_method(name, original)
    elsif singleton.method_defined?(name)
      singleton.remove_method(name)
    end
  end

  def with_recording_unscoped(relation)
    existed = RecordingStudio.const_defined?(:Recording, false)
    recording_class = existed ? RecordingStudio.const_get(:Recording) : Class.new
    RecordingStudio.const_set(:Recording, recording_class) unless existed
    singleton = recording_class.singleton_class
    unscoped_existed = recording_class.respond_to?(:unscoped)
    original_unscoped = recording_class.method(:unscoped) if unscoped_existed
    singleton.define_method(:unscoped) { relation }

    yield
  ensure
    if unscoped_existed
      singleton.define_method(:unscoped, original_unscoped)
    elsif singleton&.method_defined?(:unscoped)
      singleton.remove_method(:unscoped)
    end
    RecordingStudio.send(:remove_const, :Recording) unless existed
  end
end
