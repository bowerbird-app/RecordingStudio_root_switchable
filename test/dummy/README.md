# Dummy App

This Rails app exists to validate RecordingStudioRootSwitchable in a real host application.

## What It Covers

- Devise authentication with a seeded admin user
- `Current.actor` wiring for Recording Studio events
- Multiple declared RecordingStudio 6.1 root recordings
- Configured root-switch scopes (`all_workspaces`, `client_workspaces`, and `all_roots`)
- A seeded non-workspace root (`Team`) to demonstrate `switchable_root_types` filtering
- A seeded shared root (`MessageRoot`) that is never switchable
- Device-key-backed selection persistence through `RecordingStudio::RootSwitchable::ControllerSupport`
- FlatPack layout integration, PageNav-backed gem views, and mounted engine routes for RecordingStudio, RecordingStudioAccessible, and RecordingStudioRootSwitchable
- last-used `:root_selections` metrics on the operations API (AdminRoot `:view`)

## Quick Start

```bash
bundle install
bin/rails db:setup
bin/dev
```

Then open the app and sign in with:

- The sign-in form is prefilled with the seeded admin demo user.
- Email: `admin@admin.com`
- Password: `Password`

These seeded credentials are for local demo use only.

## Useful Routes

- `/` - dummy app home page and root-switch summary
- `/published` - public page that includes root-switchable controller support without writing a device-key cookie for anonymous visitors
- `/recording_studio` - mounted Recording Studio engine
- `/recording_studio_accessible` - mounted Recording Studio Accessible engine
- `/placements` - standalone switcher, compact `:bare` and `:button` initials controls, the same list inside a host menu, and a collapsing button group
- Signed-in top nav uses `recording_studio_root_switch_dropdown(style: :default, size: :md, compact: :below_md, compact_chrome: :button)` next to a default md round icon button so a phone-width nav shows initials inside the same button box
- `/recording_studio_root_switchable/v1/root_switch?scope=all_workspaces` - root switch page for all accessible workspace roots. From the md breakpoint the list is the left column of a wide two-column page. Below md it is one column.
- `/recording_studio_root_switchable/v1/root_switch?scope=client_workspaces` - root switch page filtered to client workspaces
- `/recording_studio_root_switchable/v1/root_switch?scope=all_roots` - same page for every switchable root the actor can use
- `/users/sign_in` - Devise sign-in page
- `/up` - Rails health check

## Why This App Exists

Use this app to verify the root-switching addon end to end. It demonstrates per-device persistence, actor-aware access filtering, multiple scopes, and fallback to the default accessible root when a saved selection no longer qualifies.

## switchable_root_types Example

The seed data creates an `Operations Team` root using the `Team` model (a non-`Workspace` root type) and grants access to demo users.

In `config/initializers/recording_studio_root_switchable.rb`, the `all_roots` scope sets `switchable_root_types` to include Workspace, Page, and MessageRoot. Team stays out of the switch UI because its type is not allowlisted.

## Shared roots Example

The seed data also creates a `Studio Messages` `MessageRoot` declared with `shared: true`. Shared roots are domain forests, not owned buckets. Accessible does not list them in `root_recordings_for`, and Root Switchable never switches into them — even when the host intentionally returns them from `available_roots` and lists `MessageRoot` in `switchable_root_types`.
