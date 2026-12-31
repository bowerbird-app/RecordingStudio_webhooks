# Migration Notes

This engine requires Recording Studio `>= 7.0`, `< 8.0`, Accessible
`>= 0.44.0`, `< 1.0`, Metrics `>= 0.7.2`, `< 1.0`, and Flatpack `>= 0.1.341`.
Development Gemfiles pin Recording Studio `v7.17.0`. Accessible `v0.71.0`
requires Recording Studio `>= 7.7.0`, `< 8.0`.

## 0.14.0

No webhook table migration. Mount paths and inbound URLs stay the same.

Development pins: core `v7.17.0` (`~> 7.17`), flat_pack `v0.5.42` (`~> 0.5`),
Accessible `v0.71.0`, Admin `v2.34.1`, Notifications `v0.32.2`, Orderable
`v0.12.4`, API `v1.33.0`, Moveable `v6.1.1`, Icons `v0.6.0`, Metrics
`v0.12.0`, Logs `v0.9.0`, Trashable `v1.3.4`, Cache `v0.11.0`. Root Switchable
is `v0.22.1`. Gemspec floors stay unchanged.

## 0.13.1

No webhook table migration. Mount paths and inbound URLs stay the same.

Staff webhook notices use `category: :webhook`. Settings groups them under
**Webhook**. Override the label with
`recording_studio.notifications.categories.webhook` if needed.

## 0.13.0

No webhook table migration. Mount paths and inbound URLs stay the same.

Optional staff notices need `recording_studio_notifications` `>= 0.32.0` and
`recording_studio_admin` `>= 2.34.0`. Schedule `dispatch_due` so overdue
retries can notify. Hosts without those gems skip the notices.

Development pins: core `v7.8.0` (`~> 7.8`), flat_pack `v0.5.10` (`~> 0.2`),
Accessible `v0.56.0`, Admin `v2.34.0`, Notifications `v0.32.0`, Orderable
`v0.12.4`, API `v1.21.2`, Moveable `v6.1.0`, Icons `v0.5.0`, Metrics
`v0.10.0`, Logs `v0.8.2`, Trashable `v1.2.3`, Cache `v0.8.0`. Root Switchable
is `v0.16.1`.

## 0.12.0

No webhook table migration.

Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have
not. Copy them from Recording Studio and migrate:

- `add_recording_studio_recordings_root_type_creation_index` (7.4)
- `enforce_recording_studio_recording_root_invariant` (7.5)
- `replace_recording_studio_recordings_root_index` (7.7)

The dummy app does not install those three migrations.

flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual
`flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller
registration. Hosts on flat_pack 0.1.x still resolve. The gemspec floor stays
`flat_pack >= 0.1.341`.

Development pins: core `v7.8.0` (`~> 7.8`), flat_pack `v0.2.0` (`~> 0.2`),
Accessible `v0.56.0`, Admin `v2.19.1`, Metrics `v0.10.0`, Logs `v0.8.2`,
Trashable `v1.2.3`, Cache `v0.8.0`. Root Switchable is `v0.16.1`.

## 0.11.1

No webhook table migration.

Hosts MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations. Copy them
from Recording Studio and migrate:

- `add_recording_studio_recordings_root_type_creation_index` (7.4)
- `enforce_recording_studio_recording_root_invariant` (7.5)
- `replace_recording_studio_recordings_root_index` (7.7)

The dummy app does not install those three migrations. Fresh host installs
get the same changes from Recording Studio's `db/install_migrate`.

Development pins: core `v7.7.1`, flat_pack `v0.1.378`, Accessible `v0.54.1`,
Admin `v2.19.0`, Metrics `v0.9.2`, Logs `v0.8.1`, Trashable `v1.2.1`, Cache
`v0.7.1`. Root Switchable stays `v0.16.0`.

## 0.11.0

Run the new engine migration. It adds `signing_secret` on endpoints:

```bash
bin/rails generate recording_studio_webhooks:migrations
bin/rails db:migrate
```

Every provider needs a signature check, or `unsigned: true`. Intake rejects
a provider with neither (`signature_unconfigured`). Unsigned providers
authenticate with `Authorization: Bearer` or
`X-Recording-Studio-Webhook-Token`. A path token is accepted only when the
provider has a signature check.

`provider.hmac_signature` checks HMAC-SHA256 of `"#{timestamp}.#{raw_body}"`.
The per-endpoint secret is encrypted and shown once at creation. Set Active
Record encryption keys (`primary_key`, `deterministic_key`,
`key_derivation_salt`) before creating those endpoints.

## 0.10.2

No database migration. Inbound authentication requires the token recording,
the endpoint recording, and the endpoint's root recording to be kept. A
trashed endpoint or workspace is rejected with the same generic unauthorized
response as an unknown or disabled endpoint.

## 0.10.1

No database migration. Attempt URLs, intake, signature checks, dispatch,
and retries are unchanged.

Staff admin attempt pages, the stuck retries card, and the provider,
endpoint, and action filter menus stay on the current root. The filter
helpers take the admin context.

## 0.10.0

No webhook table migration. Recording Studio 7 adds
`recording_studio_events.root_recording_id`. Hosts copy that migration from
Recording Studio and migrate. The dummy app vendors the same migration.

`RecordingStudio.root_recording_for` only finds a root. Create one with
`RecordingStudio.create_root_recording!(recordable, actor:)`. This engine
does not create roots. Dummy seeds and tests do.

Set `config.authorize_write`. A new root calls it with `recording` and
`root_recording` nil, so the callback has to allow that create. Do not set
`allow_unauthorized_writes`.

Admin `2.15` removed `site_admin_recording_resolver`. Set
`RecordingStudioAccessible.configuration.admin_root_resolver` to the kept
admin root. `Api::Access` reads `RecordingStudioAccessible.admin_root`.
When that resolver is unset, API access still uses Admin's
`access_recording_resolver`.

## 0.9.1

No database migration. Gemspec floors are unchanged.

Sidekiq 8 schedules delayed jobs with `Client.push` and an `at` timestamp.
`Client.push_at` is gone. Hosts on the default Sidekiq dispatcher do not
change configuration.

Endpoint create and update show validation errors from the saved recordable.
The providers table search matches `endpoints.provider_name`.

## 0.9.0

No database migration.

Admin authorization defaults through Accessible on the current root. Hosts
that already set the featured_in Accessible `admin_authorizer` and
`admin_recording_scope` hooks can delete those assignments. Set either hook
to `nil` to keep the admin UI unavailable.

Pin Accessible `v0.24.2`, Recording Studio `v6.5.0`, and Metrics `v0.7.3`.
Admin stays `v2.5.1`.

## 0.8.0

Hosts must run the engine migrations.

```bash
bin/rails generate recording_studio_webhooks:migrations
bin/rails db:migrate
```

`RemovePlaintextTokenFromEndpointTokens` drops the `token` column when it
exists. Digest is already `NOT NULL`, so the migration does not backfill.
Down adds an empty `token` column; plaintext cannot be restored from a
digest.

New installs get the four tables without a `token` column. The drop
migration is a no-op when that column is already gone.

Point providers at `POST /<mount>/inbound` with
`Authorization: Bearer` or `X-Recording-Studio-Webhook-Token`. Build that
URL with `recording_studio_webhooks_inbound_header_path`.
`recording_studio_webhooks_inbound_path(endpoint_token:)` still names the
path-token route. That route is deprecated: tokens in URLs end up in
server logs. Previously issued `/inbound/:endpoint_token` URLs still
authenticate.

Pin Recording Studio `v6.3.0` and Metrics `v0.7.2`. Admin stays `v2.5.1`.
This gem no longer ships a Bundler `Gem::Specification` prepend to widen
`recording_studio` requirements.

Engine `ApplicationController` includes `RecordingStudio::ControllerLayout`.
`config.layout = nil` keeps core's Default Layout.

## 0.7.2

No database migration.

Admin date-range filters pass `preset_name:` to
`FlatPack::DateRangeInput::Component`. FlatPack Apply writes the preset key and
dispatches bubbling `change` events, then `flat-pack--flatpack-date-picker:apply`.
Do not keep a host Apply click handler next to those events. Reload kit
JavaScript. Development Gemfiles pin Flatpack tag `v0.1.341`.

## 0.7.0

No database migration. The generated migration still creates exactly four
PostgreSQL UUID tables.

`config.layout` defaults to `nil`. `nil` uses the host Recording Studio
layout, then `recording_studio/default_layout`. `false` renders with no
layout. A String is a layout name. A callable must accept `controller:` and
return a String, `nil`, or `false`.

```ruby
RecordingStudioWebhooks.configure do |config|
  config.layout = nil
end
```

Engine controllers call `recording_studio_layout`. Do not include
`RecordingStudio::UsesDefaultLayout` and do not set
`layout "recording_studio/default_layout"`.

Page headings belong in `content_for :title` and `content_for :subtitle`.
Back and close belong in `flat_pack_page_nav`. Right-side actions belong in
`register_page_nav` or `recording_studio_page_nav_right`.

Development Gemfiles pin Recording Studio `v6.1.0` and Flatpack tag
`v0.1.331`. Accessible `v0.21.0`, Metrics `v0.6.1`, Admin `v2.5.1`, Root
Switchable `v0.11.0`, Cache `v0.5.1`, and Trashable `v0.11.3` still
declare `recording_studio` below 5.
`test/support/widen_recording_studio_requirement.rb` relaxes that
requirement before Bundler setup so this repository can boot. Dummy and
engine Cards use Flatpack `background`, `border`, `shadow`, and the rest
of the Card keywords. Do not pass `style:` to `FlatPack::Card`.

## Earlier notes

Hosts on Recording Studio 4.2 used the notes below. 0.7.0 replaces that
requirement.

Install the engine migration after the host application's
`recording_studio_recordings` table exists:

```bash
bin/rails generate recording_studio_webhooks:migrations
bin/rails db:migrate
```

Hosts upgrading from Recording Studio 3.x must also install core's harden
indexes migration (`harden_recording_studio_indexes_and_constraints`) before
relying on 4.0 uniqueness and timeline indexes.

The generated migration creates exactly four PostgreSQL UUID tables:
endpoints, endpoint tokens, inbound events, and action attempts. It has a foreign
key to `recording_studio_recordings`, so it must run after Recording Studio's
migrations.

Endpoints are tree objects (`recording_studio_recordable`). Inbound events and
action attempts are exhaust tables, not children of the recording tree.

Do not edit a copied migration to add plaintext token, provider secret, raw
header, or raw payload columns. Use host credentials for verifier material and
the engine's safe metadata/policy fields only.


```bash
bin/rails generate recording_studio_webhooks:migrations
bin/rails db:migrate
```

The generated migration creates exactly four PostgreSQL UUID tables:
endpoints, endpoint tokens, inbound events, and action attempts. It has a foreign
key to `recording_studio_recordings`, so it must run after Recording Studio's
migrations.

Do not edit a copied migration to add plaintext token, provider secret, raw
header, or raw payload columns. Use host credentials for verifier material and
the engine's safe metadata/policy fields only.

## 0.6.6

No migration. Action attempts charts ignore nil `completed_at`. Engine admin
pages use the Admin engine's Webhooks section path instead of a host
`recording_studio_admin_webhooks_path`.

## 0.6.5

No migration. Runtime `recording_studio_metrics` is `>= 0.3.0, < 0.6`. Dummy
and development pin git tag `v0.5.0`.

## 0.6.4

No migration. Action attempts `stuck=1` uses the same `Metrics::STUCK` rule as
the Stuck retries card and skips the `completed_at` window. The Event status
card is gone; `webhook_events.by_status` is unchanged.

## 0.6.3

No migration. The Admin Webhooks section now links Providers, Endpoints, and
Actions as well as Webhook traffic, Action attempts, and Tokens, so those
screens are enabled on hosts that list sections on the Admin root. The Action
attempts hub card and screen both count `completed_at` in Admin `last_4_weeks`.
The Action attempts chart applies the status filter.

## 0.6.2

No migration. Admin Webhooks hub cards read `webhook_attempts.stuck`,
`webhook_attempts.oldest_stuck_age`, `webhook_attempts.failed_over_time`, and
`webhook_events.by_status`. The Admin Webhooks section links Action attempts
so that screen is enabled on hosts that list sections on the Admin root.
Failed attempts and Action attempts (`status=failed`) both use the current
root, `completed_at`, and Admin `last_4_weeks`. Webhook traffic puts status,
provider, and endpoint in the filter modal. Admin stays optional and is not a
gemspec dependency.

## 0.6.1

No migration. Pin `recording_studio_metrics` to `>= 0.3.0, < 0.4`. MCP 0.17.0
lists one tool per registered metric. Timeseries tools take `from`, `to`, and
`interval`. Other webhook metrics do not.

## 0.6.0

No migration. Adds `webhook_attempts.failed_over_time` and `webhook_events.by_status`.

