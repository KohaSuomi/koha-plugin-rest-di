# koha-plugin-rest-di

This is a REST API plugin for Koha. It provides extended API support for Discovery Interfaces such as VuFind.

Note that this plugin requires Koha functionality that is only available from Koha 23.11. Releases for other versions are also available.

Most of the functionality has been ported from the KohaSuomi version of Koha (see  https://github.com/KohaSuomi/Koha).

Not all the functionality has been thoroughly tested yet.

See CHANGELOG.md for information about changes in this plugin.

## Downloading

You can download the relevant *.kpz file from the [release page](https://github.com/NatLibFi/koha-plugin-rest-di/releases).

Latest version may not support older Koha versions. Please choose an appropriate version.

## Installing

The plugin is installed by uploading the KPZ (Koha Plugin Zip) package of a released version on the Manage Plugins page of the Koha staff interface.

To set up the Koha plugin system you must first make some changes to your install:

1. Change `<enable_plugins>0<enable_plugins>` to ` <enable_plugins>1</enable_plugins>` in your koha-conf.xml file.
2. Confirm that the path to `<pluginsdir>` exists, is correct, and is writable by the web server.
3. Restart your webserver.

Once the setup is complete you will need to enable plugins by setting UseKohaPlugins system preference to 'Enable'.

You can upload and configure the plugin on the Administration -> Plugins -> Manage Plugins page.

### Required User Permissions

To use all the functionality the plugin provides, the following permissions are needed for the user account used to authenticate for the API:

 - circulate_remaining_permissions
 - catalogue
 - borrowers
   - edit_borrowers
   - view_borrower_infos_from_any_libraries
 - reserveforothers
 - modify_holds_priority
 - place_holds
 - updatecharges
   - payout
   - remaining_permissions

### Installing without a KPZ package

If you need to use the plugin without a KPZ package (e.g. to use a version cloned from git):

1. As above, make sure the plugin system is configured and enabled.
2. Create the path Koha/Plugin/Fi/KohaSuomi/ under the ` <pluginsdir>`
3. Symlink the DI.pm file and DI directory to the Koha/Plugin/Fi/KohaSuomi/ directory.
4. Add data for the plugin to Koha's MySQL database:

        insert into plugin_methods (plugin_class, plugin_method) values
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'abs_path'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'api_namespace'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'api_routes'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'as_heavy'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'bundle_path'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'canonpath'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'catdir'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'catfile'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'configure'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'curdir'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'decode_json'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'disable'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'enable'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'except'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'export'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'export_fail'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'export_ok_tags'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'export_tags'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'export_to_level'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'file_name_is_absolute'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'get_metadata'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'get_plugin_dir'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'get_plugin_http_path'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'get_qualified_table_name'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'get_template'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'go_home'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'import'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'is_enabled'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'max'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'mbf_dir'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'mbf_exists'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'mbf_open'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'mbf_path'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'mbf_read'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'mbf_validate'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'new'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'no_upwards'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'only'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'output'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'output_html'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'output_html_with_http_headers'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'output_with_http_headers'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'path'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'plugins'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'require_version'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'retrieve_data'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'rootdir'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'search_path'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'store_data'),
            ('Koha::Plugin::Fi::KohaSuomi::DI', 'updir');

## Configuration

After installing or upgrading the plugin, open the plugin's "Configure" page in
the staff interface (Administration -> Plugins -> Manage Plugins). When
installing from git without a KPZ package, click "Refresh plugin list" (or
re-upload) once so the new `configure` method is registered in `plugin_methods`.

### Messaging transport exposure

By default the `messaging_preferences` endpoints expose every message transport
that has a row in the `message_transports` table, and reject modifications that
reference transports that have no row. The `messaging_transport_exposure`
setting adds a plugin-level allow-list on top of the database, so transports can
be exposed or hidden for the discovery interface **without** changing
`message_transports` (which is shared with the staff interface and notice
delivery).

The setting is managed through a checkbox matrix on the configuration page:
for every messaging option you select whether all database-configured
transports, only the checked transports, or none are exposed, and optionally
override the digest/single mode. The page maintains the underlying JSON
document for you; its format is documented below for manual edits to the
`plugin_data` table.

The value is a JSON object mapping message attribute names (as shown on the
configuration page) to either an array of allowed transport types, or an object
with `transports` and/or `digest` keys, with an optional `*` key as the default
for names that have no explicit entry:

```json
{
  "Hold_Filled":    ["email", "sms", "suomifi"],
  "Advance_Notice": { "transports": ["email"], "digest": "never" },
  "Item_Due":       { "digest": "only" },
  "Auto_Renewals":  []
}
```

- Names not listed (and no `*`) keep the current behavior.
- An array value is shorthand for `{ "transports": [...] }`.
- A listed name (or `transports`) only exposes the given transports; they are
  still intersected with `message_transports`, so a transport that is not
  deliverable can never be selected. `GET` responses omit hidden transports and
  `PUT` requests that set them fail with HTTP 400 and a `not exposed` error.
- An empty transports list disables the option entirely in this API.
- Empty/missing setting disables filtering. An invalid configuration is logged
  and ignored, so a typo cannot lock patrons out of messaging preferences.

### Digest/single option override

The optional `digest` key on an entry controls whether the digest-vs-single
choice is exposed to patrons via this API, regardless of the `is_digest` rows in
the database:

- `"never"` — hide the digest option; patrons only get single (non-digest)
  notices for this option. The digest toggle reports `configurable: false,
  value: false`, transports that only have digest notices stop being exposed,
  and a `wants_digest` of `1` on save is coerced to `0`.
- `"only"` — hide the single option; this option is always a digest for the
  exposed transports. Toggle reports `configurable: false, value: true`,
  transports that only have single notices stop being exposed, and a
  `wants_digest` of `0` is coerced to `1`.
- Omitted — the `is_digest` database configuration applies unchanged.

This is useful for an option like `Hold_Filled` where the Finnish libraries
expose hold-ready notices exclusively as email or suomifi digests: set
`{"Hold_Filled": {"transports": ["email", "suomifi"], "digest": "only"}}` to
present a single, digest-only choice in Finna without editing `message_transports`
(which would also change staff-interface behavior and delivery).

Note that system preferences still apply on top of this (SuomiFiMessaging,
TalkingTechItivaPhoneNotification, SMSSendDriver, EnhancedMessagingPreferences
and EnhancedMessagingPreferencesOPAC must be enabled for the endpoints at all).

### Digest behavior per transport

Some notice types exist only as digests (e.g. `HOLDDGST` for hold availability).
To let clients know this, every `messaging_preferences` preference object
includes a `transport_digests` map alongside `transport_types`:

```json
"transport_types":   { "email": true, "sms": true, "suomifi": true },
"transport_digests": { "email": "mixed", "sms": "mixed", "suomifi": "only" }
```

Possible values per transport type:

- `"only"` - notices via this transport are always sent as a digest
  (only `is_digest = 1` rows exist for the option, e.g. a suomifi HOLDDGST-only
  configuration)
- `"mixed"` - both digest (`is_digest = 1`) and single (`is_digest = 0`)
  notices are configured for this transport
- `"none"` - notices via this transport are never digests

The value reflects only transports exposed after filtering (system preferences
and the allow-list above), and the plugin configuration page shows the same
digest behavior for all transports currently present in `message_transports`.

## Building a Release

A GitHub Action will build the release provided the commit includes a suitable version tag:

1. `git tag -a vX.Y.Z -m "Release X.Y.Z"` (Feel free to provide a longer message too, it's displayed on the Releases page)
2. `git push --tags origin main`

To manually build a release locally, run `./build.sh`.

