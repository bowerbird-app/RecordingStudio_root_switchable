# RecordingStudio Root Switchable

RecordingStudioRootSwitchable is a Rails engine addon for `RecordingStudio`.

It lets a host app resolve and persist a current root recording per actor, per device, and per scope without mutating recordings, recordables, or events.

## What the gem provides

- a gem-owned `recording_studio_root_switchable_selections` table
- request-local state under `RecordingStudio::RootSwitchable::Current`
- per-device persistence through an encrypted cookie-backed `device_key`
- configuration hooks for scopes, available roots, defaults, labels, descriptions, and page copy
- helper APIs for `current_root`, `current_root_recording`, `current_root_recordable`, and `current_root_scope_key`
- a dedicated FlatPack-powered root-switch page
- a FlatPack dropdown, a host-menu list, and a button-group `menu_row` for the same accessible roots
- a create-root entry in the switcher, from `creatable_root` or the `new_root_path` shorthand
- default access integration through `RecordingStudioAccessible`
- site-wide last-used selection metrics on the operations API (`:root_selections`)

This addon was derived from the Recording Studio gem template and keeps the same engine-oriented structure, dummy app workflow, install generator, migration generator, and FlatPack-first UI conventions while replacing the template sample feature with root-switching behavior.

## Upgrading to 0.23.0

No migration. No public API change. No host-app change.

Development and dummy pins move to Recording Studio `v7.17.0` (`~> 7.17`),
FlatPack `v0.5.42` (`~> 0.5`), Accessible `v0.71.0` (`~> 0.71`), Cache
`v0.11.0` (`~> 0.11`), Metrics `v0.12.0` (`~> 0.12`), and Trashable
`v1.3.4` (`~> 1.3`, `require: false`). Published gemspec floors are
unchanged. `view_component` stays `4.19.0`.

```ruby
gem "recording_studio_root_switchable", "~> 0.23.0"
```

## Upgrading to 0.22.1

No migration. Signed-in hosts do not need a code change. Hosts that read
`Current.device_key` for anonymous visitors should handle a nil value.

The gem writes the device-key cookie only when a signed-in actor is present,
or when a root switch needs a persisted key. Anonymous pages, 404s, and
redirects no longer send `Set-Cookie` for
`recording_studio_root_switchable_device_key`. Signed-in requests keep the
same cookie name, attributes, and one-year lifetime. An existing cookie is
read and is not rewritten.

Anonymous visitors who never switch now have a nil `Current.device_key`.
Hosts that used that value as a visitor id, including a
`RecordingStudio_conversions` `VisitorId` fallback, must not assume it is
present.

```ruby
gem "recording_studio_root_switchable", "~> 0.22.1"
```

## Upgrading to 0.22.0

No migration. No public API change.

Switch rows in the dropdown and collapsed list, and each switch form on
the full-screen switch page, set `data-fp-page-transition="clear"`.
Hosts with `layout_page_transition = :clear` clear the layout while the
`PATCH` switch is in flight, including same-URL redirects. The New
workspace item does not set the attribute.

A host that overrides `root_switches/show` or the switcher rows keeps
its own markup.

```ruby
gem "recording_studio_root_switchable", "~> 0.22.0"
```

## Upgrading to 0.21.0

No migration. No public API change.

The default access check loads authorized root ids in one query when
Recording Studio Accessible implements `authorized_root_recording_ids`.
A custom `available_roots` lambda uses that same check. A custom
`access_check` still runs once per root. A root where the actor only has
a grant on a child recording stays out of the switcher.

`resolve_current_root` keeps its result for the same actor, device, and
scope for the rest of the request. Switching roots, pruning a selection,
or creating a root recording or access grant drops that memo before the
next read.

```ruby
gem "recording_studio_root_switchable", "~> 0.21.0"
```

## Upgrading to 0.20.0

No migration. No public API change. No gem stylesheet.

The full-screen switch page sets `content_for :page_width` to `wide` and
places the root list in column 1 of a Flatpack grid (`cols: 2`). From the
`md` breakpoint the grid is two columns. Below `md` it stays one column.
Column 2 is empty. On `recording_studio/default_layout`, close, the title,
and the primary action share that page width.

A replacement layout should read `content_for(:page_width)` when the header
should match the list width. A host that overrides `root_switches/show`
keeps its own markup.

```ruby
gem "recording_studio_root_switchable", "~> 0.20.0"
```

## Upgrading to 0.19.0

No migration from this gem. Require `flat_pack` `>= 0.2.7`, `< 1.0`.
Development and dummy pins move to FlatPack tag `v0.2.7` (`~> 0.2`).

Compact triggers use Flatpack's own dropdown APIs. `:below_md` passes
`icon_only: :below_md`. `:always` passes `icon_only: true`. The initials
avatar sits in the leading slot. `compact_chrome: :bare` uses Flatpack's
quiet `ghost` style with `round: true` (the workspace-switcher demo).
`:button` keeps the caller's `style:` and the round icon-only size for
`size:`. `badge_size:` still selects the avatar size. Drop
`stylesheet_link_tag "recording_studio_root_switchable"`. The gem stylesheet
is gone. Rebuild the host Tailwind sheet so Flatpack's `max-md:` button
classes are generated.

A refused new-root row is a disabled Flatpack dropdown item. `description:`
is the reason.

```ruby
gem "recording_studio_root_switchable", "~> 0.19.0"
gem "flat_pack", "~> 0.2", github: "bowerbird-app/flatpack", tag: "v0.2.7"
```

## Upgrading to 0.18.0

No migration from this gem. Require `flat_pack` `>= 0.2.4`, `< 1.0`.
Development and dummy pins move to FlatPack tag `v0.2.4` (`~> 0.2`).
FlatPack 0.1 no longer resolves.

Switch rows, the divider, the new-root link, the no-JS picker link, and the
new-root modal button are FlatPack dropdown items. The disabled new-root row
still shows its reason on a second line.

Hosts that moved to FlatPack 0.2 already removed the manual
`flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller
registration. That still applies.

```ruby
gem "recording_studio_root_switchable", "~> 0.18.0"
gem "flat_pack", "~> 0.2", github: "bowerbird-app/flatpack", tag: "v0.2.4"
```

## Upgrading to 0.17.0

No migration from this gem. Development and dummy pins move to Recording
Studio `v7.8.0` (`~> 7.8`), FlatPack `v0.2.0` (`~> 0.2`), Accessible
`v0.56.0` (`~> 0.56`), Cache `v0.8.0` (`~> 0.8`), Metrics `v0.10.0`
(`~> 0.10`), and Trashable `v1.2.3` (`~> 1.2`, `require: false`). Published
gemspec ranges already accept those tags. `view_component` stays `4.19.0`.

Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have
not (`add_recording_studio_recordings_root_type_creation_index`,
`enforce_recording_studio_recording_root_invariant`, and
`replace_recording_studio_recordings_root_index`). This gem does not ship
them.

flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual
`flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller
registration. Hosts that stay on FlatPack 0.1.x still resolve.

```ruby
gem "recording_studio_root_switchable", "~> 0.17.0"
```

## Upgrading to 0.16.1

No migration from this gem. Development and dummy pins move to Recording
Studio `v7.7.1`, Accessible `v0.54.1`, Cache `v0.7.1`, Metrics `v0.9.2`,
Trashable `v1.2.1`, and FlatPack `v0.1.378`. Published gemspec ranges
already accept those tags.

Hosts that move to Recording Studio 7.7 MUST run the Recording Studio 7.4,
7.5, and 7.7 migrations
(`add_recording_studio_recordings_root_type_creation_index`,
`enforce_recording_studio_recording_root_invariant`, and
`replace_recording_studio_recordings_root_index`). This gem does not ship
them. Hosts that use Accessible access requests run Accessible's
access-request migrations.

```ruby
gem "recording_studio_root_switchable", "~> 0.16.1"
```

## Upgrading to 0.16.0

No migration. Require `recording_studio` `>= 7.0`, `< 8.0` (was
`>= 6.3.0`, `< 8.0`). Also require `recording_studio_accessible`
`>= 0.44.0`, `< 1.0` and `recording_studio_metrics` `>= 0.9.0`, `< 1.0`.
Cache stays `>= 0.5`, `< 1.0`.

`RecordingStudio.root_recording_for` only finds a root and returns nil when
there is none. Create a root with
`RecordingStudio.create_root_recording!(recordable, actor:)`. That call runs
`authorize_write` with `recording`, `root_recording`, and `parent_recording`
all nil, so the host authorizer has to allow a root create. Do not set
`allow_unauthorized_writes`.

This gem does not create roots. Hosts that used to rely on
`root_recording_for` to insert one should switch those call sites.

```ruby
gem "recording_studio_root_switchable", "~> 0.16.0"
```

## Upgrading to 0.15.1

No migration. Require `recording_studio` `>= 6.3.0, < 8.0` (was `< 7`).
The floor stays `6.3.0`. Development pins stay on `v6.7.0`.

```ruby
gem "recording_studio_root_switchable", "~> 0.15.1"
```

## Upgrading to 0.15.0

No migration. The switcher can start a new root. The host still owns the
create form. The gem never writes a recording, a recordable, or an event.

`new_root_path`, `new_root_label`, and `new_root_icon` still work. When that
path is set and the scope has exactly one `switchable_root_types` entry, it
becomes one creatable type and the menu links to the gem gate for that type.
When the scope has zero or several switchable types, `new_root_path` stays a
direct link to the host form. Setting `creatable_root` and `new_root_path` on
the same scope raises `ArgumentError`. A creatable type must be in
`switchable_root_types` and must not be a shared root. That raises at
configure.

Yield `:recording_studio_new_root_modal` at the end of the host layout. The
several-type picker is a FlatPack modal, and the menu closes if the modal
stays inside it. One creatable type does not need the yield.

```erb
<%= yield :recording_studio_new_root_modal %>
```

```ruby
gem "recording_studio_root_switchable", "~> 0.15.0"
```

## Upgrading to 0.14.0

No migration. `compact_chrome:` defaults to `:bare`, which is the 0.13.0
compact badge. Pass `compact_chrome: :button` when the compact trigger should
keep the caller's FlatPack button chrome and match an icon-only button of
the same `size:`. Load `recording_studio_root_switchable` after Tailwind.
Bump the pin.

```ruby
gem "recording_studio_root_switchable", "~> 0.14.0"
```

## Upgrading to 0.13.0

No migration. Pass `compact: :below_md` when the switcher sits in a narrow
top nav. The compact badge is a FlatPack Avatar, default `badge_size: :sm`
to match a TopNav account avatar. Compact mode has no chevron. The default
(`compact:` omitted or `nil`) still shows the full workspace name. Bump the pin.

```ruby
gem "recording_studio_root_switchable", "~> 0.13.0"
```

## Upgrading to 0.12.0

No migration. The mounted switch page now requires Recording Studio
Accessible `:view` on the current root. A signed-in actor is not enough.
When there is no current root, Accessible must still be present so the
empty switcher can render. The workspace list is unchanged: it stays
scoped through Accessible `root_recordings_for` / `authorized?`.

Development and dummy pins move to Recording Studio `v6.5.0`, Accessible
`v0.24.2`, Metrics `v0.7.3`, and Trashable `v0.12.3`. Recording Studio 6.5
fails closed without `config.authorize_write`; the dummy initializer sets
an Accessible write policy (`:edit` on the root; Access rows allow
`AccessCreationContext.allowed?`, else `:admin`), not `actor.present?`.
Dummy seed grants via `bootstrap_owner_access!` / `grant_access` with no
policy swap.
Published gemspec floors are unchanged. This gem
does not ship Admin.

```ruby
gem "recording_studio_root_switchable", "~> 0.12.0"
```

## Upgrading to 0.11.7

No migration. The switch page now uses FlatPack 0.1.341 PageNav Spec
`with_close` instead of `flat_pack_page_nav` `anchor_href:` kwargs.
Development and dummy pins stay on FlatPack tag `v0.1.341`. Card stays
`background:` / `border:` / `shadow:`.

Delete a copied switch page that only existed to call `with_close`. The gem
view does that now. Hosts that still pass `anchor_href:` on
`flat_pack_page_nav` can keep doing so; the helper still accepts it.

```ruby
gem "recording_studio_root_switchable", "~> 0.11.7"
```

## Upgrading to 0.11.6

No migration and no host-app change. The published gemspec floors are
unchanged. Lockfiles bump Rails `8.1.4` → `8.1.4.1`. `rack` stays
`3.2.8`, `nokogiri` `1.19.7`, `loofah` `2.25.3`,
`rails-html-sanitizer` `1.7.2`; dummy `net-ssh` stays `7.3.8`.

```ruby
gem "recording_studio_root_switchable", "~> 0.11.6"
```

## Upgrading to 0.11.5

No migration. Require `recording_studio` `>= 6.3.0, < 7` and `flat_pack`
`>= 0.1.341`. Hosts on Recording Studio 6.1 or FlatPack below 0.1.341 stay
on `0.11.4`. Development and dummy pins stay on Recording Studio `v6.3.0`
and FlatPack `v0.1.341`. The switch page uses `flat_pack_page_nav` and Card
`background:` / `border:` / `shadow:`.

```ruby
gem "recording_studio_root_switchable", "~> 0.11.6"
```

## Upgrading to 0.11.4

No migration and no host-app change. The published gemspec floors are
unchanged. This release refreshes development and dummy pins: FlatPack
`v0.1.332` → `v0.1.341`, Accessible `v0.23.1` → `v0.24.0`, Cache
`v0.6.0` → `v0.6.2`, and Metrics `v0.7.0` → `v0.7.2`. Recording Studio
stays on `v6.3.0`. Lockfiles also pick up Bundler Audit patches
(`rack` `3.2.8`, `nokogiri` `1.19.7`, `loofah` `2.25.3`,
`rails-html-sanitizer` `1.7.2`, `puma` `8.0.2`; dummy also `bcrypt`
`3.1.22`, `devise` `5.0.4`, `msgpack` `1.8.7`, `net-ssh` `7.3.8`).

```ruby
gem "recording_studio_root_switchable", "~> 0.11.4"
```

## Upgrading to 0.11.3

No migration and no host-app change. The public `flat_pack` requirement is
still `>= 0.1.315`. This release only refreshes the development and dummy
FlatPack pin from `v0.1.329` to `v0.1.332`.

```ruby
gem "recording_studio_root_switchable", "~> 0.11.3"
```

## Upgrading to 0.11.2

No migration and no host-app change. The public `recording_studio_cache`
requirement is still `~> 0.5`. This release only refreshes development and
dummy pins: Recording Studio `v6.1.0` → `v6.3.0`, FlatPack `0.1.319` →
`0.1.329`, and `io-console` `0.9.4` → `0.9.5` in the lockfiles.

```ruby
gem "recording_studio_root_switchable", "~> 0.11.2"
```

## Upgrading to 0.11.1

No migration and no host-app change. Bump the gem.

The Bundler shim `test/support/widen_recording_studio_requirement.rb` is gone.
Development Gemfiles pin Accessible `v0.23.1`, Cache `v0.6.0`, Metrics
`v0.7.0`, and Trashable `v0.12.0` because those gemspecs allow
`recording_studio` 6.1.0.

`0.10.1` was never tagged (`v0.10.0` then `v0.11.0`). Use `0.11.0` or later.

```ruby
gem "recording_studio_root_switchable", "~> 0.11.1"
```

## Upgrading to 0.11.0 (Recording Studio 6.1 layout)

No migration. Require `recording_studio` >= 6.1.0 and `flat_pack` >= 0.1.315.
This repo pins Recording Studio tag `v6.1.0` and Flatpack commit
`1fcbafe94f8eb118f0a22182f63f5110fcc97a56` (`FlatPack::VERSION` `0.1.319`).
Lock `view_component` at `4.19.0` (`>= 4.14, < 5`).

`config.layout` now uses the Recording Studio layout setting. `nil` follows
`RecordingStudio.configuration.layout`, then `"recording_studio/default_layout"`.
`false` renders no layout. A String is a layout name. A callable is invoked as
`call(controller:)` and returns a String, `nil`, or `false`. A Symbol, a blank
string, or a positional parameter raises `ArgumentError`.

The gem blank layout is gone. The switch page sets `content_for :title` from
page copy and calls `flat_pack_page_nav` for close. The default layout draws
one heading, the top nav, and flash. The switch card uses the full width of
that layout.

A scope may link to a host form that creates a root. Leave `new_root_path`
unset and the link stays hidden. A String is used as the path. A callable is
invoked with `controller:`, `actor:`, `device_key:`, `scope:`,
`current_root_recording:`, and `return_to:`. Return `nil` or `false` when this
actor cannot create a root. The gem drops any path that is not a same-origin
relative path, then adds `return_to` when the path does not already include it.
`new_root_label` is the link text. A blank label uses page copy
`new_root_action_label`, then the English "New workspace".

`new_root_icon` is the FlatPack icon name on that link. Leave it unset and the
link uses page copy `new_root_action_icon`, then `"plus"`. A String or Symbol
is an icon name (`"folder"`, `:sparkles`). `false` or `""` draws the label
with no icon. The same values work as `new_root_icon:` on the dropdown and
list helpers. See `docs/new_root.md`.

The dropdown, the collapsed list, and the switch page top nav share that path.
`recording_studio_new_root_path(scope:, return_to:)` returns it for a host link
of your own. Pass `new_root_path: false` to hide the link on one dropdown or list.

```ruby
gem "recording_studio", github: "bowerbird-app/RecordingStudio", tag: "v6.1.0"
gem "flat_pack", github: "bowerbird-app/flatpack", ref: "1fcbafe94f8eb118f0a22182f63f5110fcc97a56"
gem "view_component", "4.19.0"
gem "recording_studio_root_switchable", "~> 0.11.0"
```

## Upgrading to 0.10.1 (FlatPack 0.1.311)

No migration. The runtime floor stays `flat_pack >= 0.1.304`. This repo pins
tag `v0.1.311`.

The mounted switch page still closes with `PageNav` `with_close`. `anchor_label:`
raises on FlatPack 0.1.311. The list sits in a card with `background: :default`,
`border: :default`, and `shadow: :none` (the old `style: :default` card: default
fill, 1px border, no shadow). FlatPack 0.1.310 stopped putting `h-full` on
`Card`. This page does not add it back. The card sits in the show template's
`flex flex-col` wrapper, which has no fixed height, and the default blank
layout's `main` is a flex row with no fixed height, so `h-full` would not
change the painted height.

FlatPack 0.1.311 requires `view_component` >= 4.14, < 5. These lockfiles resolve
`view_component` 4.19.0 (GHSA-8qw7-6phv-7q6p). `crass` stays 1.0.8
(GHSA-pq4g-8rxf-4g29). This gem does not depend on either gem directly. A host
on `flat_pack` < 0.1.311 stays on `view_component` `~> 4.12.0` through FlatPack
itself, so it cannot take that fix until it bumps `flat_pack` to >= 0.1.311.

```ruby
gem "flat_pack", github: "bowerbird-app/flatpack", tag: "v0.1.311"
gem "recording_studio_root_switchable", "~> 0.10.1"
```

## Upgrading to 0.10.0 (switcher placements)

No migration. Require `flat_pack` >= 0.1.304 (this repo pins tag `v0.1.305`).

The switcher is a FlatPack dropdown. FlatPack opens and closes it. The gem Stimulus
controller is gone. Remove a host pin if you added one:

```ruby
# delete this pin
pin_all_from RecordingStudioRootSwitchable::Engine.root.join("app/javascript/recording_studio_root_switchable/controllers"),
             under: "controllers/recording_studio_root_switchable",
             to: "recording_studio_root_switchable/controllers"
```

```js
// delete this eager load
eagerLoadControllersFrom("controllers/recording_studio_root_switchable", application)
```

`position:` on `recording_studio_root_switch_dropdown` is now `placement:`, the FlatPack name.

The mounted switch page uses `PageNav` `with_close`. FlatPack removed `anchor_label` and `anchor_url`. If you overrode that view, switch the close control to `with_close(href:, tooltip:)`.

Scan this gem's `app/components` in the host Tailwind build. The install generator adds those `@source` lines for new installs.

```ruby
gem "flat_pack", github: "bowerbird-app/flatpack", tag: "v0.1.305"
gem "recording_studio_root_switchable", "~> 0.10.0"
```

## Upgrading to 0.9.8

No migration and no host-app change. CI runs every test under `test/dummy/test`,
and SimpleCov output under `test/dummy/coverage/` stays untracked.

## Upgrading to 0.9.7 (Metrics 0.6)

No migration. >= 0.3, < 1.0 (tested with 0.6.1). Dummy and this repo pin
tag `v0.6.1`. Registration is unchanged.

```ruby
gem "recording_studio_metrics", github: "bowerbird-app/RecordingStudio_metrics",
                                tag: "v0.6.1"
gem "recording_studio_root_switchable", github: "bowerbird-app/RecordingStudio_root_switchable",
                                        tag: "v0.9.7"
```

## Upgrading to 0.9.6 (Metrics 0.5)

No migration. Metrics 0.3 through 0.5 are in range. Dummy and this repo pin
tag `v0.5.0`. Registration is unchanged.

```ruby
gem "recording_studio_metrics", github: "bowerbird-app/RecordingStudio_metrics",
                                tag: "v0.5.0"
gem "recording_studio_root_switchable", github: "bowerbird-app/RecordingStudio_root_switchable",
                                        tag: "v0.9.6"
```

## Upgrading to 0.9.4 (Metrics 0.3 / MCP tool names)

Registration is unchanged. Boot still calls
`RecordingStudioRootSwitchable::Metrics.register!`, which registers
`:root_selections` with `RecordingStudioMetrics.register` and
`api_authorize` via `RecordingStudioRootSwitchable::Api::Access.can_view?`
(AdminRoot `:view`). This gem does not call
`RecordingStudioMetrics::Api.register!`. The host registers Metrics endpoints
once:

```ruby
RecordingStudioMetrics::Api.register!(api: :operations)
```

RecordingStudio MCP 0.17 advertises one read-only tool per exposed metric.
The tool name replaces the identifier's single dot with a hyphen.

| Metric identifier | MCP tool | Kind |
| --- | --- | --- |
| `root_selections.active_actors_7d` | `root_selections-active_actors_7d` | scalar |
| `root_selections.active_actors_30d` | `root_selections-active_actors_30d` | scalar |
| `root_selections.active_devices_30d` | `root_selections-active_devices_30d` | scalar |
| `root_selections.by_device_type` | `root_selections-by_device_type` | breakdown |
| `root_selections.by_platform` | `root_selections-by_platform` | breakdown |
| `root_selections.by_browser` | `root_selections-by_browser` | breakdown |

`from`, `to`, and `interval` apply only to timeseries. This gem has none.
Windows are last-used cutoffs on each metric (`7d` / `30d`). Do not send a
date range.

### Upgrade steps

No migration. Pin Metrics 0.3 and bump this gem:

```ruby
gem "recording_studio_metrics", github: "bowerbird-app/RecordingStudio_metrics",
                                tag: "v0.3.1"
gem "recording_studio_root_switchable", github: "bowerbird-app/RecordingStudio_root_switchable",
                                        tag: "v0.9.4"
```

## Upgrading to 0.9.0 (shared cache rate limiter)

Non-breaking for normal Numeric `limit` / `period` configs. Keys, config API,
and HTTP responses stay the same; the adapter also keeps main-era edge cases
the shared limiter would otherwise flip (`limit <= 0` increments first;
String `period` fails open).

### What changed

- `SwitchRateLimiter` delegates to `RecordingStudioCache::RateLimiter` from
  `recording_studio_cache` `v0.5.0` instead of a bespoke `Rails.cache.increment`
  helper.
- Same TTL keys (`recording_studio_root_switchable:switch_rate:…`), same
  `config.switch_rate_limit`, same fail-open cache errors, same `429` from the
  mounted switch page when over limit. For `limit.to_i <= 0`, the adapter still
  calls `store.increment` first, then `count.to_i <= limit.to_i` (raise fails
  open). A non-Numeric `period` (e.g. `"60"`) still fails open.

### Upgrade steps

No migration. Add the cache gem pin and bump this gem:

```ruby
gem "recording_studio_cache", github: "bowerbird-app/RecordingStudio_cache", tag: "v0.5.0"
gem "recording_studio_root_switchable", github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.9.0"
```

## Upgrading to 0.8.0 (translatable page_copy)

Rendered English is unchanged when you leave `page_copy` unset or keep using
plain Strings. Two host-visible behaviors do change — see Upgrade steps.

### What changed

- Default mounted-page `page_copy` strings ship as Rails I18n keys under
  `recording_studio.root_switchable.page_copy.*` and resolve **at render time**
  (per request / `I18n.locale`), never at boot.
- `DEFAULT_PAGE_COPY` remains the public English default table and the
  `default:` fallback for each key.
- `config.page_copy` still wins over gem translations. Each value may be a plain
  String, an I18n key (Symbol or `i18n:`-prefixed String), a callable, or a
  locale Hash. See [Page copy](#page-copy) below.
- No dependency on `recording_studio_internationalization`.

### Behavior changes

1. **Symbol `page_copy` values are I18n keys.** Scope-level (and global) Symbols
   used to render via `to_s`. They are now looked up with `I18n.t` at render
   time. Use a plain String for fixed copy in every locale.
2. **`configuration.page_copy` returns a fresh merged hash.** Mutating that hash
   in place no longer updates stored config. The hash may also contain unresolved
   Symbol, Hash, or callable values — use `page_copy_for` for rendered strings.

Keys added:

| Key | English |
| --- | --- |
| `recording_studio.root_switchable.page_copy.title` | Switch |
| `recording_studio.root_switchable.page_copy.subtitle` | *(blank)* |
| `recording_studio.root_switchable.page_copy.scope_heading` | Scopes |
| `recording_studio.root_switchable.page_copy.roots_heading` | Available |
| `recording_studio.root_switchable.page_copy.current_selection_label` | Current selection |
| `recording_studio.root_switchable.page_copy.device_label` | Device key |
| `recording_studio.root_switchable.page_copy.persistence_hint` | *(blank)* |
| `recording_studio.root_switchable.page_copy.selected_badge` | Current |
| `recording_studio.root_switchable.page_copy.switch_action_label` | Switch |
| `recording_studio.root_switchable.page_copy.empty_state_title` | Nothing to switch |
| `recording_studio.root_switchable.page_copy.empty_state_body` | There are no options available right now. |

Left untranslated on purpose: root labels from callers/database, flash notices
built from selected labels, icon/style tokens, and dummy-app chrome.

### Upgrade steps

No migration is required. If you relied on Symbol `to_s` labels or mutated
`configuration.page_copy` in place, update those call sites as above. To
translate defaults, define the same `recording_studio.root_switchable.page_copy.*`
keys in the host's `config/locales`. To force fixed copy in every locale, keep
using plain Strings in `config.page_copy`.

## Upgrading to 0.6.0 (interface text / I18n)

This is a non-breaking upgrade. Rendered English interface text is unchanged.

### What changed

- Static copy in the gem's own blank layout, root-switch page PageNav close label,
  and dropdown empty-selection label uses Rails I18n keys under
  `recording_studio.root_switchable`.
- The gem ships English only in `config/locales/en.yml` (Rails engines load that
  path by default). There is no dependency on
  `recording_studio_internationalization`.
- This gem never shipped a top-level `recording_studio_root_switchable.*` locale
  file. New strings use only the nested namespace.

Keys added:

| Key | English |
| --- | --- |
| `recording_studio.root_switchable.layout.title` | Recording Studio |
| `recording_studio.root_switchable.layout.application_name` | Recording Studio |
| `recording_studio.root_switchable.navigation.close` | Close |
| `recording_studio.root_switchable.dropdown.none_selected` | None selected |

### Upgrade steps

No migration is required. English hosts need no change. To override or add
another language, set the keys above in the host's `config/locales`.

## Upgrading to 0.5.0 (shared roots)

Use this checklist when moving from `0.4.0` to `0.5.0` on RecordingStudio 4.1 shared roots.

### 1. Upgrade sibling gems first

```ruby
gem "recording_studio", "~> 4.1"                 # e.g. tag v4.1.0
gem "recording_studio_accessible", "~> 0.6"      # e.g. tag v0.6.0
gem "recording_studio_root_switchable", "~> 0.5"
```

```bash
bundle update recording_studio recording_studio_accessible recording_studio_root_switchable
```

### 2. Declare shared roots correctly (if you use them)

```ruby
class MessagesRoot < ApplicationRecord
  recording_studio_recordable label: "Messages", root: true, shared: true
end
```

Enable Accessible on domain children beneath the shared root, not on the shared root itself. Accessible `0.6.0` already excludes shared roots from `root_recordings_for`.

### 3. Expect the switcher to ignore shared roots

Root Switchable never resolves, shows, or switches into a shared root — even when:

- a custom `available_roots` returns one
- `switchable_root_types` lists the shared type
- a legacy selection still points at a shared root (it is destroyed and an owned default is used)

No migration is required for this gem.

### 4. Smoke-test root switching

- Mounted switch page and dropdown only list owned roots
- Shared roots never appear as switch targets
- Team / other type filters via `switchable_root_types` still work

## Upgrading to 0.4.0 (RecordingStudio 4.0)

Use this checklist when moving from `0.3.x` (RecordingStudio 3) to `0.4.0` (RecordingStudio 4). Prefer `0.5.0` if you are already on RecordingStudio 4.1.

### 1. Upgrade sibling gems first

```ruby
gem "recording_studio", "~> 4.0"                 # e.g. tag v4.0.0
gem "recording_studio_accessible", "~> 0.6"      # RS 4 support release
gem "recording_studio_root_switchable", "~> 0.4"
```

Until Accessible `0.6.0` is tagged on `main`, pin the published support branch/ref your team uses for that release.

```bash
bundle update recording_studio recording_studio_accessible recording_studio_root_switchable
```

### 2. Install and run RecordingStudio 4.0 migrations

```bash
bin/rails generate recording_studio:migrations
bin/rails db:migrate
```

Resolve any duplicate root recordings before the unique-root index is created. See RecordingStudio `docs/UPGRADING.md` (Upgrading To 4.0.0).

### 3. Refresh this gem’s migrations if needed

```bash
bin/rails generate recording_studio_root_switchable:migrations
bin/rails db:migrate
```

### 4. Update host recordables for Accessible 0.6

Remove the old addon mixin/API and enable the RecordingStudio capability instead:

```ruby
# before
class Workspace < ApplicationRecord
  include RecordingStudioAccessible::AllowsAccessibleChildren
  recording_studio_recordable label: "Workspace", root: true
  recording_studio_accessible_children :access
end

# after
class Workspace < ApplicationRecord
  recording_studio_recordable label: "Workspace", root: true
  RecordingStudio.enable_capability(:accessible, on: self)
end
```

Configure `access_actor_types` (required for new grants since Accessible 0.5):

```ruby
RecordingStudioAccessible.configure do |config|
  config.access_actor_types = ["User"]
end
```

### 5. Adopt RecordingStudio 4.0 API changes in host code

- Prefer `Recording.recent` or explicit `order:` (no default newest-first order).
- Do not update/destroy `RecordingStudio::Event` via ActiveRecord; use SQL `delete_all` for retention.
- Opt in to unsafe Relation/Arel/proc recordable query APIs only where required.
- Follow RecordingStudio’s 4.0 upgrade guide for `revert`, `require_actor`, and write authorization.

### 6. Smoke-test root switching

- Mounted switch page and dropdown still resolve accessible roots
- Switch persists per actor/device/scope
- Non-switchable root types remain excluded by `switchable_root_types`

## Upgrading from 0.3.1 to 0.3.5

Use this checklist when moving an existing host app onto this release line. Patch notes for each intermediate version are in [`CHANGELOG.md`](CHANGELOG.md).

### 1. Bump the gem and reinstall

```ruby
gem "recording_studio_root_switchable", "~> 0.3.5"
```

```bash
bundle update recording_studio_root_switchable
```

### 2. Copy and run new migrations

Regenerate engine migrations so any missing follow-ups land in the host app, then migrate:

```bash
bin/rails generate recording_studio_root_switchable:migrations
bin/rails db:migrate
```

In particular, ensure the selection foreign-key update that cascade-deletes selections when a root recording is removed is present (see `update_recording_studio_root_switchable_selection_foreign_key` in the engine `db/migrate` folder). Re-running the generator is safe if migrations are already installed.

### 3. Review security and privacy defaults

These defaults changed in 0.3.2. Confirm they match your product requirements:

| Setting | New default | Action if you need the old behavior |
| --- | --- | --- |
| Device-key cookie `httponly` | Always forced on | None — cannot be disabled |
| Device-key cookie `secure` | `true` in production | Override `device_key_cookie_options` only when you must serve HTTP |
| `allow_anonymous_selections` | `false` | Set `true` only if unsigned-in actors must persist selections |
| `store_raw_user_agent` | `false` | Set `true` only if you need the raw UA column populated |

`return_to` values are sanitized to same-origin relative paths before host redirect callbacks and in the dropdown helper. External or scheme-relative targets are dropped.

Optional knobs introduced or documented in this line:

```ruby
config.switch_rate_limit = { limit: 30, period: 1.minute }
config.last_used_at_touch_interval = 5.minutes
```

### 4. Expect simpler default switch-page copy

Default mounted-page `page_copy` is minimal:

- title / action label: `Switch`
- blank `subtitle` and `persistence_hint` (blank values are not rendered)

If your product needs explanatory copy, set it explicitly:

```ruby
config.page_copy = {
  title: "Switch",
  switch_action_label: "Switch",
  subtitle: "Choose the workspace for this device.",
  persistence_hint: "Saved per signed-in user and device."
}
```

Scope-level `page_copy` overrides still merge on top of the global defaults.

### 5. Fix Tailwind / FlatPack styling (if the switch UI looks unstyled)

Host Tailwind builds must scan FlatPack and this gem. After upgrading:

1. Ensure `app/assets/tailwind/application.css` includes `@source` lines for this gem and FlatPack (the install generator can inject them).
2. Link gem sources into `vendor/` so those paths resolve outside Docker-only bundle locations:

```bash
bin/rails recording_studio_root_switchable:link_tailwind_sources
bin/rails tailwindcss:build
```

Run the link task in CI before the Tailwind build if your pipeline builds CSS in a clean checkout.

### 6. Wire dropdown JavaScript (if you use `recording_studio_root_switch_dropdown`)

0.3.5 adds optimistic trigger feedback. Without the Stimulus controller, switching still works but feels slower.

In `config/importmap.rb` (the engine also registers its importmap automatically):

```ruby
pin_all_from RecordingStudioRootSwitchable::Engine.root.join("app/javascript/recording_studio_root_switchable/controllers"),
             under: "controllers/recording_studio_root_switchable",
             to: "recording_studio_root_switchable/controllers"
```

In your Stimulus loader (for example `app/javascript/controllers/index.js`):

```js
eagerLoadControllersFrom("controllers/recording_studio_root_switchable", application)
```

Load `@hotwired/turbo-rails` so dropdown forms use Turbo Drive instead of a full document reload:

```js
import "@hotwired/turbo-rails"
```

### 7. Optional APIs you can adopt

- `skip_recording_studio_root_resolution` on controllers/actions that do not need a current root
- `RecordingStudio::RootSwitchable.prune_selections!` for cleaning orphaned selection rows
- Shared helpers remain internal; host apps should keep using the public `ControllerSupport` and configuration APIs

### 8. Smoke-test

- Sign in, open the mounted switch page, and confirm title/action copy and styling
- Switch via the page and via the top-nav dropdown (if used)
- Confirm the active label updates promptly in the dropdown and the chosen root persists across refresh

## What changed since 0.3.1 (release notes)

Short summaries; full detail is in [`CHANGELOG.md`](CHANGELOG.md).

### 0.23.0
- Development and dummy pins: Recording Studio `v7.17.0`, FlatPack `v0.5.42`, Accessible `v0.71.0`, Cache `v0.11.0`, Metrics `v0.12.0`, Trashable `v1.3.4`. Gemspec floors are unchanged. Lockfile-only security updates. No migration. No public API change.

### 0.22.1
- Device-key cookie is written only for a signed-in actor or a root switch. Anonymous responses no longer send `Set-Cookie` for that cookie. Anonymous visitors who never switch have a nil `Current.device_key`. No migration.

### 0.22.0
- Switch rows and the full-screen switch forms set `data-fp-page-transition="clear"`. The New workspace item does not. No migration. No public API change.

### 0.21.0
- Default access checks use Accessible `authorized_root_recording_ids` in one query when that API exists, including a custom `available_roots` list. A custom `access_check` stays per root. Child-only grants still do not make the root switchable. `resolve_current_root` is memoized per actor, device, and scope for the request, and a switch, prune, or new root drops the memo. No migration.

### 0.20.0
- The full-screen switch page uses Flatpack page width `wide` and a two-column grid from the `md` breakpoint. The root list is column 1. Column 2 is empty. Below `md` the list stays one column. No migration. No gem stylesheet.

### 0.19.0
- Require `flat_pack` `>= 0.2.7`, `< 1.0`. Development and dummy pins move to FlatPack `v0.2.7`. Compact mode uses Flatpack `icon_only`, the leading avatar slot, and `round: true`. `:bare` is the quiet `ghost` style. The gem stylesheet is gone. A disabled new-root row is a Flatpack dropdown item with `description:`. No migration.

### 0.18.0
- Require `flat_pack` `>= 0.2.4`, `< 1.0`. Development and dummy pins move to FlatPack `v0.2.4`. Switch rows, the divider, the new-root link, the no-JS picker link, and the new-root modal button render FlatPack dropdown items. The disabled new-root row still shows its reason on a second line. No migration. FlatPack 0.1 no longer resolves.

### 0.17.0
- Development and dummy pins: Recording Studio `v7.8.0`, FlatPack `v0.2.0`, Accessible `v0.56.0`, Cache `v0.8.0`, Metrics `v0.10.0`, Trashable `v1.2.3`. Gemspec floors are unchanged. Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not. flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.

### 0.16.1
- Development and dummy pins: Recording Studio `v7.7.1`, Accessible `v0.54.1`, Cache `v0.7.1`, Metrics `v0.9.2`, Trashable `v1.2.1`, FlatPack `v0.1.378`. Includes the unreleased dummy pin refresh from main (dummy was on Recording Studio `v7.3.0` and FlatPack `v0.1.377`, and the dummy Accessible admin root points at Studio Workspace). Hosts on Recording Studio 7.7 MUST run the 7.4, 7.5, and 7.7 migrations. This gem does not copy them.

### 0.16.0
- Require Recording Studio 7 (`>= 7.0`, `< 8.0`), Accessible `>= 0.44.0`, `< 1.0`, and Metrics `>= 0.9.0`, `< 1.0`. Cache stays `>= 0.5`, `< 1.0`. `root_recording_for` is find-only. Create roots with `create_root_recording!`.

### 0.15.1
- Runtime `recording_studio` is `>= 6.3.0, < 8.0` (was `< 7`). Development pins stay on `v6.7.0`.

### 0.15.0
- The switcher can start a new root. `creatable_root` lists the types. One type goes to the gate. Several types open a FlatPack modal, with a no-JS page at `new_roots`. `before_root_create` allows, hides, or refuses. The host keeps the form. `new_root_path` stays the one-type shorthand.

### 0.14.0
- `compact_chrome: :bare` (default) or `:button` on the root switch dropdown helpers. `:button` keeps FlatPack button chrome in compact mode. Compact CSS ships in `recording_studio_root_switchable.css`. Load it after Tailwind.

### 0.13.0
- Root switch dropdown accepts `compact: :below_md` or `:always`. Narrow navs get a FlatPack Avatar initials badge (`badge_size:` default `:sm`). Compact has no chevron and no extra trigger padding/gap, so the badge sits `gap-3` from the account avatar. The full name stays in `aria-label` and `title`, and truncates from md up. Default `compact:` is unchanged aside from that truncation.

### 0.12.0
- Switch page requires Accessible `:view` on the current root (fail closed if Accessible is missing). Workspace list stays Accessible-scoped. Development pins Recording Studio `v6.5.0`, Accessible `v0.24.2`, Metrics `v0.7.3`, Trashable `v0.12.3`.

### 0.11.7
- The switch page uses FlatPack PageNav Spec `with_close` (and `with_back`) instead of `anchor_href:` kwargs. Card stays `background:` / `border:` / `shadow:`.

### 0.11.6
- Lockfile-only: Rails `8.1.4.1`. CVE floors already met (`rack` `3.2.8`, `nokogiri` `1.19.7`, `loofah` `2.25.3`, `rails-html-sanitizer` `1.7.2`).

### 0.11.5
- Runtime floors: `recording_studio` `>= 6.3.0, < 7` and `flat_pack` `>= 0.1.341`. Development pins stay on `v6.3.0` / `v0.1.341`.

### 0.11.4
- Development and dummy pins only: FlatPack `v0.1.341`, Accessible `v0.24.0`, Cache `v0.6.2`, Metrics `v0.7.2`. Recording Studio stays `v6.3.0`. Published gemspec floors are unchanged.

### 0.11.3
- Development and dummy pins only: FlatPack `v0.1.332`. Public `flat_pack` stays `>= 0.1.315`.

### 0.11.2
- Development and dummy pins only: Recording Studio `v6.3.0`, FlatPack
  `v0.1.329`, `io-console` `0.9.5`. Public `recording_studio_cache` stays `~> 0.5`.

### 0.11.1
- `0.10.1` was never tagged (`v0.10.0` then `v0.11.0`)
- Removed the Bundler `recording_studio` requirement shim. Development pins
  Accessible `v0.23.1`, Cache `v0.6.0`, Metrics `v0.7.0`, and Trashable
  `v0.12.0`.

### 0.10.1
- The mounted switch page renders on FlatPack 0.1.311
- The runtime floor stays `flat_pack` >= 0.1.304. This repo pins tag `v0.1.311`

### 0.10.0
- The same workspace list can sit in a FlatPack dropdown, a host menu, and a collapsing button group
- The Stimulus dropdown controller is gone. Require `flat_pack` >= 0.1.304

### 0.9.8
- CI runs the full dummy app suite
- Dummy SimpleCov output is no longer tracked

### 0.3.5
- Optimistic dropdown trigger update + pending state
- Dropdown forms use Turbo Drive when Turbo is loaded
- Gem Stimulus controller shipped via importmap

### 0.3.4
- Default UI title/action label: `Switch` (no backend “root” wording)

### 0.3.3
- Minimal default `page_copy`; blank subtitle/hint omitted from the page

### 0.3.2
- Security hardening (cookies, `return_to`, anonymous selections, UA storage, rate limit, FK cascade)
- Performance helpers (`last_used_at` throttle, request-local roots cache, skip resolution)
- `page_copy` configuration and shared path/device helpers
- Selection pruning API and Tailwind gem-source linker for host CSS builds

## Installation

Add the gems to your host app:

```ruby
gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"
gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"
gem "view_component", "4.19.0"
gem "recording_studio_accessible", "~> 0.71", github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"
gem "recording_studio_trashable", "~> 1.3", github: "bowerbird-app/RecordingStudio_trashable",
                                            tag: "v1.3.4", require: false
gem "recording_studio_cache", "~> 0.11", github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"
gem "recording_studio_metrics", "~> 0.12", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"
gem "recording_studio_root_switchable", "~> 0.23.0"
```

Then run:

```bash
bundle install
bin/rails generate recording_studio_root_switchable:install
bin/rails generate recording_studio_root_switchable:migrations
bin/rails db:migrate
```

If you generated an earlier copy of the selection migration before the actor compatibility fix, rerun `bin/rails generate recording_studio_root_switchable:migrations` so the follow-up actor-id conversion migration is copied into your host app.

## Host app setup

Include the controller concern anywhere you want request-local helper methods:

```ruby
class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action { Current.actor = current_user }

  include RecordingStudio::RootSwitchable::ControllerSupport

  # Optional: skip resolution on endpoints that do not need a current root.
  # skip_recording_studio_root_resolution only: %i[health]
end
```

Configure scopes in `config/initializers/recording_studio_root_switchable.rb`:

```ruby
RecordingStudioRootSwitchable.configure do |config|
  config.current_actor_resolver = ->(controller:) { Current.actor || controller.current_user }

  # Optional. nil follows RecordingStudio.configuration.layout, then
  # "recording_studio/default_layout". false renders no layout.
  # A callable is invoked as call(controller:) and returns a String, nil, or false.
  # config.layout = "application"

  # Optional: choose where to redirect after a successful switch.
  # Available args: controller:, actor:, device_key:, scope:, root_recording:, return_to:
  # return_to is pre-sanitized to a same-origin relative path (or nil).
  # config.after_switch_redirect = ->(controller:, return_to:, **) do
  #   return_to.presence || controller.main_app.root_path
  # end

  # Optional hardening / privacy knobs (defaults shown):
  # config.allow_anonymous_selections = false
  # config.store_raw_user_agent = false
  # config.last_used_at_touch_interval = 5.minutes
  # config.switch_rate_limit = { limit: 30, period: 1.minute }
  # config.device_key_cookie_options = config.device_key_cookie_options.merge(secure: Rails.env.production?)

  config.scope :all_workspaces do |scope|
    scope.label = "All workspaces"
    scope.description = "Every accessible workspace root"
    # Optional: constrain this scope to root recordings whose recordable_type matches.
    # Accepts nil/blank (no filter), strings, class-name symbols, classes, or arrays.
    # Symbols are converted with to_s, so use :"Workspace"/:Workspace rather than :workspace.
    scope.switchable_root_types = ["Workspace"]
    scope.available_roots = lambda do |actor:, **|
      RecordingStudioAccessible.root_recordings_for(actor: actor, minimum_role: :view)
    end
    scope.default_root = ->(roots:, **) { roots.first }
    # Optional. nil hides the create link. A callable can return nil or false
    # for an actor who cannot create a root. Unsafe URLs are dropped.
    # scope.new_root_path = ->(actor:, controller:, **) do
    #   next if actor.blank?
    #   controller.main_app.new_workspace_path
    # end
    # scope.new_root_label = "New workspace"
    # scope.new_root_icon = "folder"
    # scope.new_root_icon = false
  end

  # Several creatable types. path is the host form. The gem does not create
  # the recording. A type must be in switchable_root_types and must not be shared.
  # config.scope :studio do |scope|
  #   scope.switchable_root_types = ["Workspace", "Team"]
  #   scope.creatable_root "Workspace", label: "New workspace", icon: "plus", path: "/workspaces/new"
  #   scope.creatable_root "Team", label: "New team", icon: "users", path: "/teams/new",
  #     description: "People who share the work."
  #   scope.before_root_create do |ctx|
  #     next unless ctx.root_type == "Team"
  #     RecordingStudio::RootSwitchable::CreateDecision.refuse(
  #       redirect_to: "/upgrade",
  #       reason: "Teams are full on this plan. Upgrade to add another."
  #     )
  #   end
  # end
end
```

`creatable_root` is repeatable. `path` is a String or a callable. The callable
receives the same keywords as `new_root_path`, plus `root_type:`. `label`,
`icon`, and `description` may be strings or callables. One creatable type
sends the menu straight to the gate. Several types open a FlatPack modal, and
a no-JS page lists the same types at `new_roots_path`.

`before_root_create` is per scope. `config.before_root_create` is the default
when a scope sets none. The block receives a context with `actor`,
`scope_key`, `root_type`, `current_root_recording`, `controller`, `return_to`,
and `mode` (`:display` or `:gate`). Return `nil`, `true`, or `:allow` to
continue. Return `:hide` to drop the type. Return
`CreateDecision.refuse(redirect_to:, reason:)` to stop. On the menu, a refused
type stays visible and disabled, with the reason. On the gate, refuse
redirects to a sanitized `redirect_to` and flashes the reason. A raise refuses
and is logged. It does not crash the page.

Include `RecordingStudio::RootSwitchable::GuardsRootCreation` on the host
controller that renders the form. `guard_root_creation!` runs the same hook
before `new` and `create`.

```ruby
class WorkspacesController < ApplicationController
  include RecordingStudio::RootSwitchable::GuardsRootCreation

  guard_root_creation! scope: :all_workspaces, type: "Workspace", only: %i[new create]
end
```

After the host creates the root, switch into it with
`recording_studio_switch_to_root!(root_recording, scope:)`. That uses the
existing switch service, so access checks, shared-root exclusion, and the
rate limit still apply. The gem does not switch on its own.

See `docs/new_root.md`.

`switchable_root_types` defaults to no filtering, preserving existing host app
behavior when it is unset or blank. When configured, it is applied after root
normalization and before the current/default/dropdown/switch result is chosen,
so excluded recordable types cannot be selected for that scope. The filter
compares against `recording.recordable_type` first and only falls back to
`recording.recordable.class.name` when the recording has no stored type.

**Shared roots are never switchable.** RecordingStudio 4.1 types declared with
`shared: true` are domain forests (for example a messages catalog), not owned
buckets. Root Switchable always excludes them via `RecordingStudio.shared_root?`,
even if `switchable_root_types` lists the type or a custom `available_roots`
returns the recording. Accessible `0.6+` also omits shared roots from
`root_recordings_for`; the gem still enforces the rule for custom scopes.

Use `switchable_root_types` when Accessible returns structural owned roots because
the actor has access to descendants inside that root tree, but those root types
should not appear in the user-facing switcher. This is a Root Switchable display
and switching policy only; it does not change RecordingStudio core root
behavior. Roots must still be declared RecordingStudio roots, and access checks
still apply before a root can be selected.

RecordingStudio 4.1 requires every configured recordable to declare its hierarchy
rules explicitly. Root Switchable only treats declared RecordingStudio roots as
switchable roots; parentless recordings are not enough. Shared roots remain
non-switchable even though they are valid RecordingStudio roots.

```ruby
RecordingStudio.configure do |config|
  config.recordable_types = ["Workspace", "Page"]
end

class Workspace < ApplicationRecord
  recording_studio_recordable label: "Workspace", root: true
end

class Page < ApplicationRecord
  recording_studio_recordable label: "Page", root: false, allowed_parent_types: ["Workspace"]
end
```

Root Switchable does not own any RecordingStudio child recordables itself, so this
gem does not need to register a capability with RecordingStudio core. The only
repo-local compatibility touchpoint is the optional
`RecordingStudioAccessible` integration used by the default scope examples and
dummy app. If your `recording_studio_accessible` version has not yet registered
its addon-owned `RecordingStudio::Access` child recordable, add this temporary
shim in your host `config/initializers/recording_studio_accessible.rb`:

```ruby
if RecordingStudio.respond_to?(:register_capability)
  RecordingStudio.register_capability(
    :accessible,
    source: "recording_studio_accessible",
    child_recordables: ["RecordingStudio::Access"]
  )
end
```

This gem now expects a RecordingStudio 4-compatible
`recording_studio_accessible ~> 0.3` release.

## How query scoping works

The gem does not automatically scope every query in your app to a workspace.

Instead, it resolves a current root once per request and exposes that root through request-local state:

- `RecordingStudio::RootSwitchable.current_root`
- `RecordingStudio::RootSwitchable.current_root_recording`
- `RecordingStudio::RootSwitchable.current_root_recordable`
- `RecordingStudio::RootSwitchable.current_root_scope_key`

That means a host app does **not** need to start every query by re-discovering the workspace. The usual pattern is:

1. set the current actor
2. include `RecordingStudio::RootSwitchable::ControllerSupport`
3. let the gem resolve the active root for the request
4. use the resolved root only in the parts of the app that are meant to be workspace-aware

### Typical controller usage

```ruby
class ProjectsController < ApplicationController
  def index
    workspace = current_root_recordable
    return head :not_found unless workspace

    @projects = Project.where(workspace: workspace)
  end
end
```

### Service usage

```ruby
class SyncWorkspace
  def self.call
    root_recording = RecordingStudio::RootSwitchable.current_root_recording
    return unless root_recording

    WorkspaceSyncJob.perform_later(root_recording.id)
  end
end
```

### Explicit resolution when you need it

```ruby
resolution = RecordingStudio::RootSwitchable.resolve_current_root(
  controller: self,
  actor: Current.actor,
  device_key: RecordingStudio::RootSwitchable.current_device_key,
  scope_key: "all_workspaces"
)

workspace = resolution.root_recording&.recordable
```

### What the gem owns vs what the host app owns

The gem answers: "Which root is current for this actor, on this device, in this scope?"

The host app answers: "Which queries or services should use that current root?"

This separation is intentional. It keeps the gem from applying hidden global query scoping across the host app.

### Configuration sources and precedence

The engine loads optional configuration from two places during boot, in this order:

1. `config/recording_studio_root_switchable.yml`
2. `config.x.recording_studio_root_switchable`

If both sources set the same key, `config.x.recording_studio_root_switchable` wins because it is merged second.

If `config/recording_studio_root_switchable.yml` is absent, the engine skips it and continues booting. If either configuration source is malformed, uses unsupported keys, or provides values with the wrong shape, boot now fails fast with `RecordingStudioRootSwitchable::ConfigurationError` so the host app does not silently fall back to defaults.

Supported boot-time configuration keys are:

- `device_key_cookie_name`
- `device_key_cookie_options`
- `layout`
- `page_copy`
- `after_switch_redirect`

`page_copy` must be a hash whose keys match the documented copy fields exposed by
the gem. See [Page copy](#page-copy) for the four value forms and precedence.

Default copy is intentionally minimal (`Switch` title + list actions only) and avoids backend "root" wording. Blank `subtitle` and `persistence_hint` values are omitted from the page. Hosts can override any field, for example:

```ruby
config.page_copy = {
  title: "Switch",
  switch_action_label: "Switch",
  subtitle: "Optional context shown under the title.",
  persistence_hint: "Optional note above the list."
}
```

Filtering rules (such as which root types are switchable) belong in scope configuration and docs, not in default page copy.

`layout` chooses the Rails layout for the mounted switch page.
`RecordingStudio::Layout.accept` checks the value on assignment.

- `nil`, the default, uses `RecordingStudio.configuration.layout`, then `"recording_studio/default_layout"`.
- `false` renders no layout.
- A String is a layout name. A blank String raises `ArgumentError`.
- A callable is invoked as `call(controller:)` and returns a String, `nil`, or `false`. A Symbol or a positional parameter raises `ArgumentError`.

The switch page sets `content_for :title` from page copy and calls
`flat_pack_page_nav` with a Spec block: `with_back`, and `with_close` when
the return URL is present. It also sets `content_for :page_width` to `wide`.
`recording_studio/default_layout` draws one heading, the top nav, and flash
inside that Flatpack page width, so the close control, the title, and the
primary action share one measure. The list sits in column 1 of a Flatpack
grid with `cols: 2`. From the `md` breakpoint the grid is two columns and
column 2 is empty. Below `md` the grid is one column and the list uses the
full width of the page. A host layout that replaces the default has to
render `:title`, flash, and `flat_pack_page_nav_tag`. Read
`content_for(:page_width)` in that layout when the header should use the
same width as the list. Load `flat_pack/variables`, `flat_pack/application`,
and `flat_pack/rich_text` before the host Tailwind sheet. The grid classes
live in Flatpack, so this page does not add a gem stylesheet and does not
need a Tailwind scan of the gem views.

### Interface text

The close control uses `recording_studio.root_switchable.navigation.close`
with English `default: "Close"`. The dropdown empty-selection label and
mounted-page `page_copy` stay under `recording_studio.root_switchable` in
`config/locales/en.yml`. The document title is `content_for :title`, then
`RecordingStudio.configuration.app_name`. Hosts can override these keys in
their own `config/locales`. Root labels and flash notices built from selected
labels stay caller- or data-driven. This gem does not ship a legacy top-level
`recording_studio_root_switchable.*` locale file.

### Page copy

Mounted-page titles, badges, switch actions, and empty states resolve through
`RecordingStudioRootSwitchable.configuration.page_copy_for` at render time.

**Precedence** (highest first):

1. `config.page_copy` / scope `page_copy` for that key
2. Gem (or host) translation for `recording_studio.root_switchable.page_copy.<key>`
3. English default from `DEFAULT_PAGE_COPY`

Hosts translate defaults by defining the same keys in their own `config/locales`
(for example `config/locales/fr.yml`). No boot-time memoization: changing
`I18n.locale` between requests changes the rendered strings.

Each `page_copy` value may be one of four forms. For optional keys only
(`subtitle`, `persistence_hint`), `nil` is also allowed and stays blank/omitted
at render:

**1. Plain String** — fixed in every locale (today's behavior; backward compatible):

```ruby
config.page_copy = { title: "Switch workspace" }
```

**2. I18n key** — looked up with `I18n.t` at render time:

- A `Symbol` is always an I18n key.
- A `String` is an I18n key only when it starts with `i18n:` (the prefix is
  stripped). A bare `i18n:` (empty key) falls back to the gem page_copy key for
  that field. Any other String is a literal so existing configs keep rendering
  verbatim.
- If the configured key is missing, lookup falls back to
  `recording_studio.root_switchable.page_copy.<key>` in the **current** locale,
  then to the English default.

```ruby
config.page_copy = {
  title: :"my_app.root_switch.title",
  selected_badge: "i18n:my_app.root_switch.badge"
}
```

**3. Callable** — evaluated per request. Keyword args (`key:`, `locale:`) are
passed only when the callable declares them; otherwise a positional `key` is
passed when arity allows, else it is called with no arguments:

```ruby
config.page_copy = {
  title: -> { "Switch" },
  selected_badge: ->(key) { key.to_s.humanize },
  switch_action_label: ->(key:, locale:, **) { locale == :fr ? "Changer" : "Switch" }
}
```

**4. Hash keyed by locale** — current locale, then `I18n.default_locale`, then
the gem's `recording_studio.root_switchable.page_copy.<key>`:

```ruby
config.page_copy = {
  title: { en: "Switch", fr: "Changer" }
}
```

### Actor expectations

The gem is actor-agnostic. It persists selections through a polymorphic `actor` reference and expects the host app to expose the current actor through `Current.actor` or a custom `config.current_actor_resolver`.

### Device-key persistence

Selections are remembered by `actor + device_key + scope_key`.

- `device_key` is a generated random identifier stored in an encrypted cookie
- the cookie is written when a signed-in actor is present, or when a root switch needs a persisted key
- anonymous responses read an existing cookie and do not write a new one
- anonymous visitors who never switch have a nil `Current.device_key`; do not treat that value as a visitor id
- clearing cookies creates a new device context
- the cookie does not replace authentication; access is revalidated against the current actor on every restore
- production hosts enable `secure` cookies by default and should serve the mounted page over HTTPS
- anonymous actor-less selections are disabled by default; set `allow_anonymous_selections = true` only when required
- raw user-agent strings are not stored unless `store_raw_user_agent = true`
- hosts can prune orphaned rows with `RecordingStudio::RootSwitchable.prune_selections!`

### Scope keys

Scope keys are host-defined identifiers such as `workspace`, `team`, or `account`. Each scope decides:

- which roots are available
- which root is the default
- how labels and descriptions are rendered
- whether a candidate root is valid and accessible

Switchable roots must be valid RecordingStudio 4.0 root recordings. By default,
the available root list comes from
`RecordingStudioAccessible.root_recordings_for(actor:, minimum_role: :view)`.
That list can include a root where the actor only has a child grant. The
default access check drops those roots. When Accessible implements
`authorized_root_recording_ids`, the check is one query for every candidate.
A custom `access_check` still runs once per root. Each candidate is also
revalidated through RecordingStudio's public root APIs before it can become
current.

Repeated `resolve_current_root` calls in one request reuse the first result
when the actor, device, and scope are unchanged. The memo is keyed by those
three, so a second actor or device in the same request does not see the
first result. Switching, pruning a selection, or creating a root recording
or access grant clears it immediately.

## Public API

```ruby
RecordingStudio::RootSwitchable.current_root
RecordingStudio::RootSwitchable.current_root_recording
RecordingStudio::RootSwitchable.current_root_recordable
RecordingStudio::RootSwitchable.current_root_scope_key

RecordingStudio::RootSwitchable.resolve_current_root(
  controller: self,
  actor: Current.actor,
  device_key: RecordingStudio::RootSwitchable.current_device_key,
  scope_key: "all_workspaces"
)
```

## Behavior notes

- selections point at existing `RecordingStudio::Recording` rows
- only root recordings are valid selections
- selections record `last_used_at` so host apps can inspect recent usage
- saved selections are invalidated when they fall out of scope or fail access/validity checks
- fallback uses the configured default root for the active scope, then the first available root
- default access checks use `RecordingStudioAccessible.authorized_root_recording_ids` when Accessible supports it, otherwise `authorized?` per root
- the mounted switch page requires Accessible `:view` on the current root (fail closed if Accessible is missing); a signed-in actor is not enough

## Mounted engine routes

Mount the engine wherever you want:

```ruby
mount RecordingStudioRootSwitchable::Engine, at: "/recording_studio_root_switchable"
```

The gem exposes a dedicated root-switch page at:

```text
/recording_studio_root_switchable/v1/root_switch?scope=all_workspaces
```

The create gate and the no-JS type list:

```text
/recording_studio_root_switchable/v1/new_root?scope=all_workspaces&type=Workspace&return_to=/
/recording_studio_root_switchable/v1/new_roots?scope=studio&return_to=/
```

From a mounted host app, you can link to it with the engine route helper:

```ruby
recording_studio_root_switchable.root_switch_path(scope: "all_workspaces", return_to: request.fullpath)
```

The same accessible roots can sit in three places. Each one submits the existing
switch update (`PATCH` `root_switch` with `root_recording_id` and a sanitized
`return_to`). Switch rows and the full-screen switch forms set
`data-fp-page-transition="clear"` so a host with
`layout_page_transition = :clear` clears the layout while that `PATCH` is in
flight. The New workspace item does not set the attribute. Recording Studio
Accessible, `ScopeContext`, and `SwitchRoot` still decide which roots are
allowed.

On its own, a FlatPack dropdown labelled with the current root. The menu items
switch to the other accessible roots. When the scope has a creatable type, the
menu adds New… at the bottom. One type links to the gate. Several types open
the picker. The trigger stays enabled with one workspace or with none.
`new_root_path:`, `new_root_label:`, and `new_root_icon:` on a helper skip
that menu and keep the older one-link override. `new_root_icon:` overrides
the icon for that placement.
`new_root_icon: false` or `new_root_icon: ""` leaves the label and drops the icon.

```erb
<%= recording_studio_root_switch_dropdown(style: :ghost, size: :md, placement: :bottom_right) %>
<%= recording_studio_root_switch_dropdown(style: :ghost, size: :sm, compact: :below_md) %>
<%= recording_studio_root_switch_dropdown(style: :default, size: :md, compact: :below_md, compact_chrome: :button) %>
<%= recording_studio_new_root_path(return_to: request.fullpath) %>
```

`compact:` is `nil` by default (full name, truncated to a max width so a long
workspace cannot crowd the rest of the nav). `:below_md` maps to Flatpack
`icon_only: :below_md`. `:always` maps to `icon_only: true`. The initials
avatar is the leading slot. Below md the avatar is the trigger. From md up,
`:below_md` shows the avatar, the truncated name, and the chevron.
`compact_chrome:` is `:bare` by default. That uses Flatpack's quiet `ghost`
style with `round: true`, the same shape as Flatpack's workspace switcher.
A caller `style:` on a bare compact trigger is replaced by `ghost`. `:button`
keeps the caller's `style:` and `size:`, with `round: true`, so the compact
box is the round icon-only button for that size. Any other `compact_chrome:`
value raises `ArgumentError`.
`badge_size:` is a FlatPack Avatar size (`:xs`, `:sm`, `:md`, `:lg`, `:xl`,
`:"2xl"`). The default is `:sm`, unless `compact_chrome: :button` is set and
you omit `badge_size:`, in which case the badge follows `size:`. An explicit
`badge_size:` still wins. Invalid sizes raise `ArgumentError`. Flatpack's
leading slot stretches that avatar to the slot, so the painted circle follows
the button size. `:always` passes `show_chevron: false`. `:below_md` hides
the chevron below md and shows it from md up. The trigger `title` stays the
full current name. Compact mode also sets `aria-label` to that name. A blank
or emoji-only name, or the none-selected state, uses a workspace icon instead
of initials. Any other `compact:` value raises `ArgumentError`. Phone
`menu_row` output does not change.

There is no gem stylesheet. Rebuild the host Tailwind sheet after moving to
Flatpack 0.2.7 so the `max-md:` button classes exist.

A refused new-root row is a disabled Flatpack dropdown item. The reason is
`description:`.

Inside a host dropdown, render the list. The gem wraps the rows in
`FlatPack::Menu::Collapse`. The header is the current root, and the rows switch
to the others. FlatPack dropdown slots only accept a link or a bare button, so
pass the rendered list in as menu HTML:

```erb
<% menu_html = safe_join([
  render(FlatPack::Button::DropdownItem::Component.new(text: "Rename", icon: "pencil", type: "button")),
  render_recording_studio_root_switch_list
]) %>
<%= render HostMenu.new(text: "Actions", style: :secondary, menu_html: menu_html) %>
```

`recording_studio_root_switch_list_for` returns that list component when you need
the object instead of rendered HTML.

Inside a collapsing button group, pass the dropdown component. On a phone the
group asks it for `menu_row`, which is the same collapse:

```erb
<%= render FlatPack::ButtonGroup::Component.new(collapse: :menu) do |group| %>
  <% group.button(recording_studio_root_switch_for(style: :secondary, size: :md)) %>
  <% group.button(FlatPack::Button::Component.new(text: "Invite", style: :secondary, size: :md)) %>
<% end %>
```

`register_page_nav component: recording_studio_root_switch_for, role: :secondary`
and `page_nav_button_group(styles:, from:, collapse: :menu)` use that same
component. FlatPack opens and closes the dropdown. Load Turbo so the switch
uses Turbo Drive.

`Menu::Collapse` text renders at 16px while a host menu item is 14px. That
comes from FlatPack. This gem does not override it.

If you want to return the user to the page that launched the switcher, pass a `return_to`
param when linking to the mounted page and set `config.after_switch_redirect` to prefer that
path. The gem validates redirect targets and falls back to the root-switch page when the target
is blank or unsafe.

## Dummy app

The dummy app in `test/dummy/` demonstrates:

- Devise authentication with `Current.actor`
- multiple accessible workspace roots
- two scopes (`all_workspaces` and `client_workspaces`)
- `/placements` shows the dropdown, the host-menu list, and a collapsing button group
- the dummy top nav uses `compact: :below_md`, `compact_chrome: :button`,
  `style: :default`, and `size: :md` next to a default md round icon button.
  Placements shows `compact: :always` as `:bare` and as `:button`
- per-device persistence through the encrypted cookie-backed device key
- fallback behavior when a persisted selection is no longer valid
- Accessible `v0.11.1` wiring: 0.8–0.11 migrations (string `role`,
  `depends_on_recording_id`, invitations) and seeds that grant through
  `bootstrap_owner_access!` / `grant_access` instead of writing
  `RecordingStudio::Access` rows directly

Dummy credentials (`test/dummy/config/credentials.yml.enc`) are encrypted with the shared RecordingStudio_* development master key. Set `RAILS_MASTER_KEY` or put that key in `test/dummy/config/master.key` (gitignored). Keep the encrypted file; do not generate a per-repo dummy key.

Login:

- Email: `admin@admin.com`
- Password: `Password`

These dummy credentials are for local demonstration only and should never be deployed as-is.

Styled dummy screenshots need FlatPack on Tailwind’s `@source` path. From
`test/dummy`, run `bin/rails gem_sources:link` then `bin/rails tailwindcss:build`
(or `bin/dev`) before capturing. `.cursor/install.sh` does the same on a cold image.

## Cloud Agent boot

Cloud Agent Builds run `.cursor/install.sh`, then `.cursor/fetch-skills.sh`.
The install hook provisions a cold image. On a warm snapshot it skips apt,
ruby-build, db:prepare, and tailwind when Ruby, bundle, and Postgres are
already usable. If `RAILS_MASTER_KEY` is set, `install.sh` writes gitignored
`test/dummy/config/master.key` so dummy credentials decrypt. Fetch-skills always
runs last. `.cursor/start.sh` starts PostgreSQL on each boot. Rebuild with Draft
off to load a new pack. See
[Cursor skills in Cloud Agents](docs/cursor-skills.md).

## Validation

Standard validation:

```bash
bundle exec rake test
```

If dummy app boot, migrations, or assets change, also validate the dummy app flow used in CI.

## V1 non-goals

- no business-specific workspace/account semantics in gem internals
- no mutation of the RecordingStudio graph when switching roots
- no automatic global query scoping across the host app

The dedicated mounted page remains the primary switcher. Host chrome can also
render the dropdown, drop the list into its own menu, or place the dropdown
component in a collapsing FlatPack button group.

## Documentation

- Gem security notes: [`SECURITY.md`](SECURITY.md)
- Cloud Agent boot and fetched Cursor skills: [`docs/cursor-skills.md`](docs/cursor-skills.md)
