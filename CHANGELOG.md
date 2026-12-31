# Changelog

## [0.14.0] - 2026-12-31

Development Gemfiles pin Recording Studio `v7.17.0` (`~> 7.17`), flat_pack
`v0.5.42` (`~> 0.5`), Accessible `v0.71.0` (`~> 0.71`), Admin `v2.34.1`
(`~> 2.34`), Notifications `v0.32.2` (`~> 0.32`), Metrics `v0.12.0`
(`~> 0.12`), Logs `v0.9.0` (`~> 0.9`), Orderable `v0.12.4` (`~> 0.12`),
Trashable `v1.3.4` (`~> 1.3`), API `v1.33.0` (`~> 1.33`), Moveable `v6.1.1`
(`~> 6.1`), Icons `v0.6.0` (`~> 0.6`), Cache `v0.11.0` (`~> 0.11`), and
Root Switchable `v0.22.1` (`~> 0.22`). These are development and dummy pins.
Runtime gemspec floors stay `recording_studio >= 7.0, < 8.0`,
`recording_studio_accessible >= 0.44.0, < 1.0`,
`recording_studio_metrics >= 0.7.2, < 1.0`, and `flat_pack >= 0.1.341`.
Runtime dependency versions do not change.

Security: lockfile-only dependency updates (nokogiri 1.20.0, rdoc 8.2.0,
simplecov 1.3.3, websocket-driver 0.9.2, websocket-extensions 0.3.0, bootsnap
1.27.1, kamal 2.13.0). Dummy `simplecov` pin loosened from exact `0.22.0` to
`~> 1.3` so the patched 1.3.3 can resolve.

### Upgrade notes

- Bump to `0.14.0`. No webhook table migration. Mount paths and inbound URLs stay the same.
- Hosts that follow the dummy kit should move the development pins above.
- Dummy sets Recording Studio API `root_type` to `Workspace`. Hosts that load API `>= 1.26.0` must declare `root_type` on every API.
- Gemspec ranges stay unchanged. Hosts on earlier 7.x Recording Studio still resolve.

## [0.13.1] - 2026-12-22

The three staff webhook notices register with `category: :webhook`. Notification
settings groups them on a **Webhook** card. The English label is
`recording_studio.notifications.categories.webhook`.

### Upgrade notes

- Bump to `0.13.1`. No webhook table migration. Mount paths and inbound URLs stay the same.
- Hosts that override notification category copy can set
  `recording_studio.notifications.categories.webhook`.

## [0.13.0] - 2026-12-22

Staff Admin notices fire for a webhook action that fails after retries, for
retries overdue by at least 300 seconds, and for an `action_unavailable` skip.
Each notice uses `RecordingStudioNotifications.notify_admin` and links with
`RecordingStudioAdmin.screen_path`. Transient retries, `action_disabled` skips,
and recovered `dispatch_unavailable` claims stay silent. Hosts without
Notifications or Admin keep a no-op. Delivery errors are logged and do not
change attempt state.

Development Gemfiles pin Admin `v2.34.0` (`~> 2.34`), Notifications `v0.32.0`
(`~> 0.32`), and Flatpack `v0.5.10`. Admin 2.34 also needs Orderable `v0.12.4`.
Notifications 0.32 needs API `v1.21.2`, Moveable `v6.1.0`, and Icons `v0.5.0`.
Lockfiles move `action_text-trix` to `2.1.21` and `crass` to `1.0.10`.

### Upgrade notes

- Bump to `0.13.0`. No webhook table migration. Mount paths and inbound URLs stay the same.
- Optional: add `recording_studio_notifications` `>= 0.32.0` and `recording_studio_admin` `>= 2.34.0`.
- Schedule `dispatch_due`. Stuck-retry notices fire during that recovery pass.
- Hosts without Notifications or Admin skip the notices.

## [0.12.2] - 2026-12-21

Admin select filters accept `{ value:, label: }` option hashes (symbol or string
keys) so labels such as "All views" and "Per day" render as written. Older
Admin gems that lack `FilterDefinition.choice_value` / `choice_label` still
read those keys. `action_name` stays un-humanized. Endpoint labels still
truncate at 30 characters. The field label uses `display_label` when present.

### Upgrade notes

- Bump to `0.12.2`. No action is needed.

## [0.12.1] - 2026-12-17

Top-bar page-nav buttons in the engine layout use Flatpack size `:md` so they match the back and close button.

Dummy lockfile updates clear advisories in brakeman, image_processing, net-ssh, puma, rack, websocket-driver, and websocket-extensions. Development Ruby is 3.3.14.

### Upgrade notes

- Bump to `0.12.1`. No action is needed.

## [0.12.0] - 2026-11-19

Development Gemfiles pin Recording Studio `v7.8.0` (`~> 7.8`), flat_pack
`v0.2.0` (`~> 0.2`), Accessible `v0.56.0` (`~> 0.56`), Admin `v2.19.1`
(`~> 2.19`), Metrics `v0.10.0` (`~> 0.10`), Logs `v0.8.2` (`~> 0.8`),
Trashable `v1.2.3` (`~> 1.2`), and Cache `v0.8.0` (`~> 0.8`). Root
Switchable moves to `v0.16.1` (`~> 0.16`). The dummy importmap drops the
`flat_pack/heroicons` pin. Tailwind `@source` globs follow the installed
`flatpack-<rev>` checkout.

### Upgrade notes

- Bump to `0.12.0`. No webhook table migration.
- Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.
- flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.
- Gemspec ranges stay `recording_studio >= 7.0, < 8.0`,
  `recording_studio_accessible >= 0.44.0, < 1.0`,
  `recording_studio_metrics >= 0.7.2, < 1.0`, and
  `flat_pack >= 0.1.341`. Hosts on flat_pack 0.1.x still resolve.

## [0.11.1] - 2026-11-18

Development Gemfiles pin Recording Studio `v7.7.1`, flat_pack `v0.1.378`,
Accessible `v0.54.1`, Admin `v2.19.0`, Metrics `v0.9.2`, Logs `v0.8.1`,
Trashable `v1.2.1`, and Cache `v0.7.1`. Root Switchable stays `v0.16.0`.

### Upgrade notes

- Bump to `0.11.1`. No webhook table migration.
- Hosts MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations:
  `add_recording_studio_recordings_root_type_creation_index`,
  `enforce_recording_studio_recording_root_invariant`, and
  `replace_recording_studio_recordings_root_index`. Copy them from
  Recording Studio. This gem's dummy does not install those migrations.
- Accessible `v0.54.1` requires Recording Studio `>= 7.7.0`, `< 8.0`.
- Gemspec ranges stay `recording_studio >= 7.0, < 8.0`,
  `recording_studio_accessible >= 0.44.0, < 1.0`, and
  `recording_studio_metrics >= 0.7.2, < 1.0`.

## [0.11.0] - 2026-11-17

Providers must verify a signature or declare `unsigned: true`.

### Security

- Intake rejects a provider that has no signature check and is not marked
  `unsigned: true`.
- A path token is accepted only when the provider has a signature check.
  Unsigned providers must send `Authorization: Bearer` or
  `X-Recording-Studio-Webhook-Token`. The `rswh_` path segment is filtered
  from request logs.
- `hmac_signature` verifies HMAC-SHA256 over the raw body and a timestamp.
  The per-endpoint secret is encrypted, shown once, and filtered from
  inspect and logs.

### Upgrade notes

- Bump to `0.11.0`. Run the signing-secret migration.
- Set Active Record encryption keys before creating HMAC endpoints.
- Providers that previously omitted a signature verifier now fail closed
  until they register one or pass `unsigned: true`.

## [0.10.2] - 2026-11-17

Inbound tokens are rejected when the endpoint or its workspace is trashed.

### Security

- Inbound authentication succeeds only when the token recording, the endpoint
  recording, and the endpoint's root recording are kept. A trashed endpoint
  or workspace gets the same generic unauthorized response as an unknown or
  disabled endpoint.

### Upgrade notes

- Bump to `0.10.2`. No database migration.
- Requests for a trashed endpoint or workspace are unauthorized. Kept
  endpoints are unchanged.

## [0.10.1] - 2026-11-16

Staff admin reads stay on the current root.

Test coverage is 96.14% lines (2815/2928) and 71.44% branches (713/998)
across the gem and dummy suites.

### Security

- An attempt page opened by id loads the attempt only when its endpoint is
  in the current root. A foreign id returns not found. The short attempt
  URLs stay the same.
- The stuck retries card value, oldest wait, and per-action chart use the
  same root-scoped attempts as the Action attempts screen with stuck
  retries selected.
- Provider, endpoint, and action filter menus list the current root's
  current endpoints. Older endpoint versions stay out of those menus.

### Upgrade notes

- Bump to `0.10.1`. No database migration.
- Attempt URLs, intake, signature checks, dispatch, and retries are
  unchanged.
- `provider_filter_values`, `endpoint_filter_values`, and
  `action_filter_values` take the admin context.

## [0.10.0] - 2026-11-15

Recording Studio 7. `root_recording_for` only finds a root. Dummy seeds and
tests create roots with `create_root_recording!`.

Test coverage is 96.02% lines (2802/2918) and 71.43% branches (710/994)
across the gem and dummy suites.

### Changed

- Runtime `recording_studio` is `>= 7.0`, `< 8.0`. Accessible is
  `>= 0.44.0`, `< 1.0`. Metrics stays `>= 0.7.2`, `< 1.0`.
- Development pins: core `v7.0.0`, Accessible `v0.44.0`, Admin `v2.16.0`,
  Trashable `v0.17.0`, Root Switchable `v0.15.1`. Flatpack stays `v0.1.356`,
  Metrics stays `v0.8.0`, Cache stays `v0.6.3`, and Logs stays `v0.7.4`.
  Those four still allow core 7.
- The dummy `authorize_write` callback allows a present actor to create a
  root when `recording` and `root_recording` are nil. Later writes still
  need Accessible `:edit`. Access rows still go through
  `AccessCreationContext`.
- `Api::Access` reads `RecordingStudioAccessible.admin_root` when
  `admin_root_resolver` is set. Admin no longer has
  `site_admin_recording_resolver`. An unset resolver still falls back to
  Admin `access_recording_resolver`.

### Upgrade notes

- Bump to `0.10.0`. No webhook table migration.
- Install Recording Studio `>= 7.0`, `< 8.0` and copy its
  `add_root_recording_id_to_recording_studio_events` migration. The dummy
  app vendors that migration.
- Pin Accessible `>= 0.44.0`, `< 1.0`. Trashable `0.17.0` satisfies
  Accessible 0.44.
- Replace setup that created a root by calling `root_recording_for` with
  `RecordingStudio.create_root_recording!(recordable, actor:)`. Lookups stay
  on `root_recording_for` and handle `nil`.
- Keep `config.authorize_write`. Allow the create when `root_recording` is
  nil. Do not set `allow_unauthorized_writes`.
- Move a `site_admin_recording_resolver` to Accessible
  `admin_root_resolver`. The callable takes an optional `context:` keyword.
- Dummy lock updates `msgpack` to 1.8.7 and `puma` to 8.1.0. Bundler Audit
  flagged the previous versions. The dummy Gemfile constraints are unchanged.

## [0.9.1] - 2026-11-14

Test coverage is 96.05% lines (2793/2908) and 71.5% branches (705/986)
across the gem and dummy suites.

### Fixed

- Endpoint create and update copy validation errors from the recordable saved
  inside `record!` / `revise` onto the form and the flash.
- Providers table search filters
  `recording_studio_webhooks_endpoints.provider_name`. The previous query
  named the inbound events table, which that relation does not join.
- The Sidekiq dispatcher sets `at` and calls `Sidekiq::Client.push`. Sidekiq 8
  removed `Client.push_at`.

### Changed

- Development pins: core `v6.7.0`, Flatpack `v0.1.356`, Accessible `v0.31.0`,
  Admin `v2.13.0`, Metrics `v0.8.0`, Cache `v0.6.3`, Logs `v0.7.4`,
  Trashable `v0.14.0`, Root Switchable `v0.15.0`. Logs is pinned because
  Admin `v2.13.0` requires it and it is not on RubyGems.
- Gemspec floors are unchanged.

### Upgrade notes

- Bump to `0.9.1`. No database migration.
- Sidekiq stays `~> 8.1.6`. Delayed dispatch uses `Client.push` with `at`.
- No host configuration change.

## [0.9.0] - 2026-11-06

Admin authorization defaults through Accessible. Recording Studio pins move
to the current kit tags. Admin stays `v2.5.1`.

### Security

- `admin_authorizer` defaults to Accessible `:view` / `:admin` on the current
  root instead of remaining unset.
- `admin_recording_scope` defaults to the current root and its descendants
  after that Accessible check, instead of remaining unset.
- An unset recording scope no longer falls through to every recording.
- Public intake writes the accepted-event audit only when an explicit intake
  actor is passed or Recording Studio `config.actor` returns one. Core 6.5
  refuses actorless writes. Action execution reads that audit's actor onto
  the action context. It does not resolve `Current` or `config.actor` again
  in the worker. The public intake controller still does not mint a
  system-intake actor.

### Changed

- Runtime `recording_studio_accessible` is `>= 0.24.2`.
- Development pins: core `v6.5.0`, Accessible `v0.24.2`, Metrics `v0.7.3`,
  Trashable `v0.12.3`. Admin stays `v2.5.1`.

### Upgrade notes

- Bump to `0.9.0`. No database migration. The four webhook tables are unchanged.
- Pin Accessible `v0.24.2`, core `v6.5.0`, and Metrics `v0.7.3`. Admin stays
  `v2.5.1`.
- Hosts that already set `admin_authorizer` / `admin_recording_scope` to the
  featured_in Accessible hooks can delete those assignments. The gem default
  matches. Set either hook to `nil` if you still want the admin UI closed.
- Do not keep a `user.admin?` authorizer. Accessible on the current root is
  the default.
- Core 6.5 requires `config.authorize_write` and an actor on `record!`.
  Dummy `AccessCreationContext` covers `RecordingStudio::Access` rows only.
  Other dummy writes need Accessible `:edit`. Grant Accessible on seed roots
  before child writes. Dummy `page.created` uses the granted actor from
  the accepted-event audit written at intake and raises `ActorRequired`
  when that audit has none. Public HTTP intake still skips the
  accepted-event audit when no actor is passed or configured. There is
  no system-intake actor.

## [0.8.0] - 2026-11-04

Endpoint tokens are hash-only. Intake uses header credentials. Core is 6.3.

### Security

- Stop writing plaintext `token` on endpoint tokens. Lookup is digest-only.
- Migration drops the `token` column when it is present. Digest is already
  `NOT NULL`; existing tokens keep working through their stored hash. Fresh
  installs never get the column. Down re-adds an empty `token` column.
- Stop minting intake URLs that put the credential in the path. Header and
  Bearer auth are the issued form. `POST .../inbound/:endpoint_token` is
  deprecated and still accepts previously issued URLs. Tokens in URLs end
  up in server logs.
- Public intake guard matches `/inbound` and `/inbound/rswh_*` on any mount,
  including host routes such as `/webhooks/inbound`.
- `v0.7.1` was tagged after the 0.7.1 notes shipped. Those notes stay as
  written.

### Changed

- `recording_studio` is `>= 6.3.0`. Development pins tag `v6.3.0`.
- `recording_studio_metrics` is `>= 0.7.2`, `< 1.0`. Development pins tag
  `v0.7.2`.
- Dummy/dev sibling pins: Accessible `v0.24.0`, Trashable `v0.12.2`, Cache
  `v0.6.2`, Root Switchable `v0.11.4`. Admin stays `v2.5.1`.
- Engine `ApplicationController` includes `RecordingStudio::ControllerLayout`.
  `config.layout = nil` still uses core's Default Layout.
- Dummy coverage artifacts are untracked.
- Header-only `POST inbound` is declared in `config/routes.rb` as
  `inbound_header`.

### Upgrade notes

- Bump to `0.8.0`. Run the engine migrations. Hosts that already installed
  the four tables must run
  `RemovePlaintextTokenFromEndpointTokens` (copy it with
  `bin/rails generate recording_studio_webhooks:migrations` if it is not in
  `db/migrate`). Digest is already required; the migration drops `token`
  when that column exists and is a no-op on fresh installs.
- Point providers at `POST /<mount>/inbound` and send
  `Authorization: Bearer …` or `X-Recording-Studio-Webhook-Token`. Build that
  URL with `recording_studio_webhooks_inbound_header_path` (engine:
  `inbound_header_path`). `recording_studio_webhooks_inbound_path(endpoint_token:)`
  still names the path-token route so existing hosts keep working. That
  route is deprecated: tokens in URLs end up in server logs. Path-token
  URLs already issued still authenticate until you rotate.
- Pin Recording Studio `v6.3.0` and Metrics `v0.7.2`. This repository no
  longer ships `test/support/widen_recording_studio_requirement.rb`.

## [0.7.2] - 2026-11-03

Admin date-range filters use FlatPack `DateRangeInput` `preset_name:` and
FlatPack's Apply events. The Webhooks click handler is gone, so Apply has one
submit path.

### Changed

- Runtime `flat_pack` is `>= 0.1.341`. Development pins tag `v0.1.341`.
- `_filter_fields.html.erb` passes `preset_name:` to
  `FlatPack::DateRangeInput::Component`. It no longer renders a sibling
  `date_range_preset` hidden field or a Webhooks Apply click handler.

### Upgrade notes

- Bump to `0.7.2`. No database migration. The four webhook tables are unchanged.
- Requires Flatpack `>= 0.1.341`. Apply writes the hidden start, end, and
  optional preset fields, dispatches a bubbling `change` on each field, then
  `flat-pack--flatpack-date-picker:apply` on the picker root with
  `{start, end, preset}`. Reload kit JavaScript. Do not rebuild Tailwind. Do
  not rerun the install generator.
- Delete any copied `date_range_filter_controller.js` from a host importmap.
  Do not keep a host Apply click hook next to FlatPack's events.

## [0.7.1] - 2026-10-28

Cleanup, sibling pin alignment, and Flatpack layout primitives. Version stays
0.7.1 (untagged).

### Changed

- Dummy kit pins in the README now match `Gemfile`, `test/dummy/Gemfile`,
  `recording_studio_webhooks.gemspec`, and the lockfiles: Recording Studio
  `v6.1.0` (`>= 6.1.0`), Accessible `v0.11.1`, Root Switchable `v0.5.3`
  (lockfile `0.5.1`), Metrics `v0.5.0` (`>= 0.3.0`, `< 1.0`), Flatpack
  `0.1.319` at `1fcbafe94f8eb118f0a22182f63f5110fcc97a56` (`>= 0.1.315`),
  Admin git branch `cursor/rs41-accessible-06-upgrade-eb59` (lockfile `2.0.0`),
  dummy Rails `~> 8.1.1`, gemspec `rails ~> 8.1.0`, `sidekiq ~> 8.1.6`, and
  `view_component >= 4.14, < 5`.
- Coverage artifacts are gitignored. Template leftovers in Copilot instructions
  and CI’s Postgres database name now say Recording Studio Webhooks.
- `docs/admin-webhooks-hierarchy.txt` uses a `.txt` suffix.
- Dummy no longer prepends a `FlatPack::Card` `style:` mapping. Development
  pins align with the sibling kit: Flatpack `v0.1.331`, Admin `v2.5.1`,
  Accessible `v0.21.0`, Metrics `v0.6.1`, Root Switchable `v0.11.0`, Cache
  `v0.5.1`, and Trashable `v0.11.3` (`require: false`). Those Admin and
  Root Switchable tags do not pass `style:` to Card. Dummy tests give
  AdminRoot `:admin` through `bootstrap_owner_access!`. Dummy Root
  Switchable `config.layout` is `nil` (0.11.0 rejects a Symbol). Dummy
  Admin `access_recording_resolver` uses `controller&.` so Metrics API
  calls with no controller do not raise.
- Runtime `flat_pack` is `>= 0.1.331` (was `>= 0.1.315`). Development pins
  tag `v0.1.331` so the optional engine layout can use Stack and Cluster.
  `recording_studio_webhooks/application` keeps `<main>` and wraps its
  children in Stack `gap: :lg`. The page-nav row is Cluster
  `justify: :between`; the right-side actions are Cluster `justify: :end`.

### Upgrade notes

- Bump to `0.7.1`. No database migration. The four webhook tables are unchanged.
- Engine Card calls already use Flatpack keywords. Do not pass `style:` to
  `FlatPack::Card`. Dummy no longer maps that keyword. If you copied the dummy
  prepend, delete it after Admin `v2.5.1` and Root Switchable `v0.11.0`.
  Dummy/dev sibling pins are Accessible `v0.21.0`, Metrics `v0.6.1`, Cache
  `v0.5.1`, and Trashable `v0.11.3`.
- Requires Flatpack `>= 0.1.331`. Hosts still on a lower Flatpack cannot
  render the optional `recording_studio_webhooks/application` layout.

## [0.7.0] - 2026-10-27

Admin pages use Recording Studio 6.1's shared layout. The host chooses that
layout with `config.layout`.

### Changed

- `recording_studio` is `>= 6.1.0`. Development pins tag `v6.1.0`.
- `flat_pack` is `>= 0.1.315`. Development pins ref `1fcbafe94f8eb118f0a22182f63f5110fcc97a56` (`0.1.319`).
- `view_component` is `>= 4.14, < 5`.
- `RecordingStudioWebhooks.configuration.layout` accepts `nil`, `false`, a layout name, or a keyword callable.
- Engine and dummy controllers call `recording_studio_layout` instead of `RecordingStudio::UsesDefaultLayout`.
- Admin views set `content_for :title` and `:subtitle`, `flat_pack_page_nav`, and `register_page_nav`.
- Admin tables, lists, empty states, sandbox fields, and the endpoint switch use Flatpack components.
- Cards use `background`, `border`, and `shadow`. Layouts load Flatpack stylesheets before Tailwind.

### Upgrade notes

- Bump to `0.7.0`. No database migration. The four webhook tables are unchanged.
- Set `config.layout = nil` to keep the shared default layout. Set a layout name, `false`, or `->(controller:) { ... }` to override it.
- Remove `include RecordingStudio::UsesDefaultLayout` and `layout "recording_studio/default_layout"` from host controllers. Call `recording_studio_layout`.
- Replace `recording_studio_page_nav` and `FlatPack::PageNav::Component.new(back_href:)` with `flat_pack_page_nav` and `register_page_nav`. Put the page heading in `content_for :title`.
- Sibling gems that still declare `recording_studio ~> 4.x` do not resolve next to `6.1.0`. This repository widens those requirements in `test/support/widen_recording_studio_requirement.rb` before Bundler setup. Hosts should move those gems forward, or load the same widen helper before `Bundler.setup`.
- Admin 4.2 still passes `FlatPack::Card` `style:`. Flatpack 0.1.319 rejects that keyword. The dummy maps `:outlined` to `border: :strong`. Hosts should move Admin forward, or apply the same mapping, before those cards render.

## [0.6.7] - 2026-10-22

Runtime Metrics range is now `>= 0.3.0, < 1.0` (CI tested with 0.5.0). No code change.

### Changed

- Runtime dependency `recording_studio_metrics` is `>= 0.3.0, < 1.0`.
- `.ruby-version` is `3.3.12` so CI can install Ruby on ubuntu-26.04.

### Upgrade notes

- Bump to `0.6.7`. No migration.
- No code change.

## [0.6.6] - 2026-10-20

Admin Action attempts chart and engine admin pages no longer 500.

### Fixed

- Action attempts chart skips attempts with a blank `completed_at` (pending,
  retrying, queued, running). Finished-attempt counts are unchanged.
- Engine pages under the webhooks mount close to the Admin Webhooks section
  through the Admin engine helper, not a host
  `recording_studio_admin_webhooks_path`.

### Upgrade notes

- Bump to `0.6.6`. No migration.
- Hosts that mount Admin as `:admin` (not `:webhooks`) can open the engine's
  own pages without defining `recording_studio_admin_webhooks_path`.

## [0.6.5] - 2026-10-20

Runtime Metrics range now includes 0.5.x.

### Changed

- Runtime dependency `recording_studio_metrics` is `>= 0.3.0, < 0.6`.
- Dummy and development pin git tag `v0.5.0`.

### Upgrade notes

- Bump to `0.6.5`. No migration.
- Hosts on Metrics 0.3.x stay valid. Hosts can move to Metrics `0.5.0`.
- Admin chart callers that still index `[date, value]` pairs must read `x` and
  `y` (Metrics 0.5.0). This gem already emits `{ x:, y: }`.

## [0.6.4] - 2026-10-20

Admin Webhooks Stuck retries opens Action attempts with the same stuck set.

### Added

- Action attempts accepts `stuck=1`. That uses `Metrics::STUCK` (the Stuck retries
  card's rule). The default `completed_at` window is skipped so overdue retries
  still show.

### Changed

- The Stuck retries card's More link opens Action attempts with `stuck=1`.

### Removed

- Event status card (`widgets.admin_webhooks.event_status`). The
  `webhook_events.by_status` metric is unchanged.

### Upgrade notes

- Bump to `0.6.4`. No migration.
- Staff who used the Event status card should open Webhook traffic and filter
  by status. The metric is still on the operations API and MCP.

## [0.6.3] - 2026-10-20

Admin Webhooks section links include every screen the hub widgets open.

### Changed

- The Admin Webhooks section lists Providers, Endpoints, and Actions alongside
  Webhook traffic, Action attempts, and Tokens. RecordingStudio Admin enables
  those screens wherever the section is enabled, including hosts that turn the
  section on for the Admin root.
- The Action attempts hub card counts `completed_at` over Admin `last_4_weeks`,
  the same set as `/admin/screens/action_attempts`.
- The Action attempts chart keeps the status filter when it buckets by
  `completed_at`, so `status=failed` changes the chart as well as the table.

### Upgrade notes

- Bump to `0.6.3`. No migration.
- Hosts that already enable `admin_webhooks` get the extra screens. No host
  config change.

## [0.6.2] - 2026-10-19

Admin Webhooks hub cards now read registered RecordingStudio Metrics.

### Added

- Stuck retries card (`webhook_attempts.stuck`) with a count, a bar chart by
  action, and oldest wait (`webhook_attempts.oldest_stuck_age`). Links to
  Action attempts. The Admin Webhooks section links that screen so hosts that
  enable sections on the Admin root can open it.
- Event status list (`webhook_events.by_status`). Links to Webhook traffic.

### Changed

- Failed attempts chart (`widgets.admin_webhooks.action_errors`) uses
  `webhook_attempts.failed_over_time` bucketed on `completed_at`, scoped to the
  current root, over Admin `last_4_weeks`. Action attempts uses the same
  `completed_at` window so the card and `status=failed` screen match.
- Webhook traffic keeps date range and group-by inline. Status, provider, and
  endpoint sit in the filter modal.

### Upgrade notes

- Bump to `0.6.2`. No migration.
- Admin stays optional. Hosts without `recording_studio_admin` skip the cards.

## [0.6.1] - 2026-10-16

MCP 0.17.0 lists one tool per metric this gem already registers.

### Changed

- Runtime dependency `recording_studio_metrics` is `>= 0.3.0, < 0.4`.
- README Metrics names each MCP tool (the identifier's one dot becomes a hyphen)
  and says `from` / `to` / `interval` apply only to timeseries metrics.

### Upgrade notes

- Bump to `0.6.1`. No migration.
- Pin `recording_studio_metrics` to `>= 0.3.0, < 0.4` (git tag `v0.3.1`).
- This gem still does not call `RecordingStudioMetrics::Api.register!`. When
  RecordingStudio API is present, the host still registers Metrics endpoints
  once with `RecordingStudioMetrics::Api.register!(api: :operations)`.

## [0.6.0] - 2026-10-14

### Added

- `webhook_attempts.failed_over_time`: time series of attempts that ended in
  `failed`, bucketed by `completed_at`. Unit `count`. Takes `from` / `to` /
  `interval`, `group_by=action_name` (groups under `min_group_size` 5 fold into
  `other`), and the Action attempts screen filters `provider`, `endpoint`,
  `action_name`, `event_id`.
- `webhook_events.by_status`: inbound events per status (`accepted`,
  `planned`). Unit `count`. Takes the Events screen filters `provider_name`,
  `endpoint_id`, `event_type`. A breakdown, so no date window or `group_by`.
- Both use the same site scope, `:operations` exposure, and Admin root `:view`
  check as the Events and Action attempts screens. No migration.

## [0.5.1] - 2026-10-14

Site-wide metrics deny access when the admin root resolver raises.

### Fixed

- `RecordingStudioWebhooks::Api::Access.can_view?` returns false when the admin
  root resolver raises. Recording Studio Metrics discovery no longer fails the
  request with that error.

### Upgrade notes

- Bump to `0.5.1`. No migration and no configuration change.

## [0.5.0] - 2026-10-14

### Added

- `webhook_attempts.stuck` (count, unit `count`): attempts that
  `ActionAttempt.due(now - 300.seconds)` still selects and that have a
  `next_attempt_at`, i.e. scheduled retries at least 300 seconds overdue.
  The grace is `RecordingStudioWebhooks::Metrics::STUCK_RETRY_GRACE`, the
  default policy `max_retry_backoff`. Supports `group_by: action_name`
  (RecordingStudio Metrics `min_group_size` applies).
- `webhook_attempts.oldest_stuck_age` (custom scalar, unit `seconds`): whole
  seconds since the earliest `next_attempt_at` among stuck attempts, `null`
  when none.
- Both take the Admin "Action attempts" filter names: `provider`, `endpoint`,
  `action_name`, and `event_id`. Same site scope, `:operations` exposure, and
  `Api::Access.can_view?` check as the existing webhook metrics.
- README "Metrics" section documenting every webhook metric.

### Changed

- Runtime dependency `recording_studio_metrics` `~> 0.3` (GitHub tag `v0.3.1`;
  the gem reports version `0.3.0`) for `group_by`.

### Upgrade notes

- Bump to `0.5.0`. No migration.
- Pin `recording_studio_metrics` to tag `v0.3.1`.

## [0.4.0] - 2026-10-12

### Added

- English Rails I18n keys for non-view copy under `recording_studio.webhooks`
  (controller flashes and form errors). Every lookup passes an English
  `default:` so a host locale with no fallback never shows "translation missing".
- Host English override coverage: test-only fixture
  `test/dummy/test/locales/webhooks_host_override.en.yml` loaded via
  `I18n.backend.load_translations` (no `I18n.load_path` mutation) plus a
  real-page revoke flash assert.
- Always-loaded boot-order guard
  `test/dummy/config/locales/recording_studio_webhooks_host.en.yml` for the
  rarely shown `form_errors.choose_registered_provider` key, with a render
  assert on the bad-provider create path.
- Locale regression: every `lib/**/*.rb` file must not mention
  `i18n.load_path` / `I18n.load_path`.
- Render-level asserts for endpoint create, token issue, and token revoke
  English flashes.

### Changed

- Admin controller flashes and form errors resolve through
  `RecordingStudioWebhooks::Copy.t` with English `default:`.

### Upgrade notes

- Bump to `0.4.0`. No migration.
- English hosts need no change. Copy new `recording_studio.webhooks.flashes.*`
  and `form_errors.*` keys into host locale files when translating.
- Hosts override by defining the same nested keys in their own
  `config/locales`. Public constants, model validation messages, Admin DSL
  titles/subtitles/column headers, Admin cell values, raised routing errors,
  and sandbox check result hashes stay main's literal English; translate only
  at controller/view render sites.

## [0.3.0] - 2026-10-09

Site-wide Webhooks metrics register with Recording Studio Metrics for the operations API.

### Added

- `RecordingStudioWebhooks::Metrics.register!` registers `:webhook_events`,
  `:webhook_attempts`, and `:webhook_endpoints` (`blast_radius: :site`) with
  RecordingStudioMetrics. Events: `webhook_events.over_time` (`received_at`),
  `webhook_events.by_provider` (`provider_name`). Attempts: `webhook_attempts.by_status`.
  Endpoints: `webhook_endpoints.enabled` (current endpoints with `enabled: true`).
  Each metric is exposed on `:operations` only. `api_authorize` uses
  `RecordingStudioWebhooks::Api::Access.can_view?` (AdminRoot `:view`).
- Runtime dependency `recording_studio_metrics` `~> 0.2` (GitHub tag `v0.2.0`).

### Upgrade notes

- Bump to `0.3.0`. No migration.
- Add `recording_studio_metrics` at tag `v0.2.0`.
- This gem does not call `RecordingStudioMetrics::Api.register!`. When
  RecordingStudio API is present, the host registers Metrics endpoints once:

```ruby
RecordingStudioMetrics::Api.register!(api: :operations)
```

### Changed

- Dummy and root Gemfiles pin Recording Studio git tag `v4.2.2`
  (`036686aa4eaf4f945f920cf4b11be4e842de0aac`).
- Dummy and root Gemfiles pin RecordingStudio Accessible to `v0.11.1` and Root
  Switchable to `v0.5.3`. Admin stays on branch
  `cursor/rs41-accessible-06-upgrade-eb59` because tag `v2.0.4` does not contain
  the pinned commit.
- Dummy installs Accessible `0.8`–`0.11` migrations (dependent grants,
  invitations, string roles). Seeds and tests already grant through
  `bootstrap_owner_access!` and `grant_access`.

### Upgrade notes

- Hosts that follow the dummy stack should pin Accessible `v0.11.1` and Root
  Switchable `v0.5.3`, then run `bin/rails generate recording_studio_accessible:migrations`
  and `bin/rails db:migrate` so `recording_studio_accesses.role` is a string.
  Grant through Accessible public services; `RecordingStudio::Access` is readonly.

## [0.2.1] - 2026-09-02

Cloud Agent Builds fetch the skill pack at Build. Warm snapshots skip apt,
Ruby, database, and CSS provision. Product behavior is unchanged.

### Added

- Track `.cursor/environment.json`, `.cursor/install.sh`, `.cursor/fetch-skills.sh`,
  and `.cursor/start.sh`. Builds fetch RecordingStudio_cursor_plugin instead of
  reading a vendored pack. `.cursor/skills/` and `.cursor/rules/` stay gitignored.

### Fixed

- `.cursor/install.sh` skips apt, ruby-build, db:prepare, and tailwind when
  Ruby, bundle, and Postgres are already usable. A skippable provision
  failure no longer fails the Build. Fetch-skills always runs last.

### Upgrade notes

- No host or schema changes. Rebuild the Cloud Agent environment with Draft
  off so Build loads the pack.

## [0.2.0] - 2026-08-21

Recording Studio Webhooks now sits on the Recording Studio 4.2 kit.

### Changed

- Gemspec depends on `recording_studio`, `~> 4.2`.
- Dummy and root Gemfiles pin the current tagged kit: Recording Studio `v4.2.0`, Accessible `v0.6.1`, Root Switchable `v0.5.0`, FlatPack `v0.1.133`.
- Dummy authenticated screens use Recording Studio's shared default layout plus FlatPack CSS/JS instead of a custom sidebar shell.
- Dummy first-owner grants use `RecordingStudioAccessible.bootstrap_owner_access!`.
- Dummy tests use a no-op dispatcher (CI has Postgres only). Development still uses Sidekiq.
- Dummy copies of Admin section/screen templates were removed so Admin 2.0 renders those pages.
- FlatPack `v0.1.133` buttons take `href:`, not `url:`. Dummy sign-out/home buttons and leftover engine New/Done buttons were updated.
- Dummy ignores `app/webhooks` from Zeitwerk so Rails 8 CI eager load matches engine discovery.
- Dummy `test:dummy` loads schema without seeds (`db:create` + `db:schema:load`). `db:prepare` on a fresh CI database seeded Studio Workspace, so Admin traffic screens queried the wrong root.
- Dummy lockfile picks up Rails `8.1.3.1`, `json` `2.21.2`, `mail` `2.9.1`, and Brakeman `8.0.6` so dummy security CI can pass.
- Root RuboCop inherits `.rubocop_todo.yml` for existing engine offenses so 4.2 CI lint can pass without a style rewrite.

### Upgrade notes

1. Point host and dummy Gemfiles at Recording Studio `v4.2.0` (not `recording_studio/v3.0.0`) and Accessible `v0.6.1`.
2. Run `rails g recording_studio:migrations` (or install the harden indexes migration) and `db:migrate`.
3. Include `RecordingStudio::UsesDefaultLayout` (or set `layout "recording_studio/default_layout"`) for authenticated dummy/host screens. Do not copy a custom sidebar.
4. Keep recordable declarations. Webhooks still registers `Endpoint` as a tree object; inbound events and action attempts stay as exhaust tables, not children.
5. This gem is not a mixin. Do not add `RecordingStudio::Capabilities.*.to` here. Enable Accessible on the host root with `RecordingStudio.enable_capability(:accessible, on: Workspace)`.
6. For the first owner on an empty owned root, call `RecordingStudioAccessible.bootstrap_owner_access!(recording:, actor:)`. Use `grant_access` for later invites.
7. Admin `1.2.0` still requires Accessible `~> 0.3`. Dummy/root currently pin Admin's unpublished 4.2 line (`2.0.0` on `cursor/rs41-accessible-06-upgrade-eb59`) until that gem is tagged.
8. Ignore `app/webhooks` from Zeitwerk (`Rails.autoloaders.main.ignore`). Rails 8 eager-loads every `app/*` directory; the engine already requires those files itself.

## [0.1.0]

### Added

- Inbound-only `recording_studio_webhooks` Rails engine.
- Deterministic provider/action registries, exact and suffix-wildcard matching,
  policy snapshots, redaction, deduplication, action attemptning, retries, and
  Sidekiq/Active Job/custom dispatch.
- UUID endpoint, token, inbound-event, and action-attempt persistence.
- Recording Studio-scoped FlatPack administration, sandbox, generators, doctor
  and status tasks, dummy application, and Minitest coverage.

### Removed

- The unrelated template package, sample page table, hooks, services, and
  generic rename workflow.

[0.14.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.13.1...v0.14.0
[0.13.1]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.13.0...v0.13.1
[0.13.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.12.2...v0.13.0
[0.12.2]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.12.1...v0.12.2
[0.12.1]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.12.0...v0.12.1
[0.12.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.11.1...v0.12.0
[0.11.1]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.11.0...v0.11.1
[0.11.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.10.2...v0.11.0
[0.10.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.9.1...v0.10.0
[0.9.1]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.7.2...v0.8.0
[0.7.2]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.7.1...v0.7.2
[0.7.1]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.7.0...v0.7.1
[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.6.7...v0.7.0
[0.6.7]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.6.6...v0.6.7
[0.4.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/bowerbird-app/RecordingStudio_webhooks/releases/tag/v0.1.0
