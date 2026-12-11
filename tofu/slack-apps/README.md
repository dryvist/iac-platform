# Slack apps root

This root manages every Slack app through the reusable
[`tofu/modules/slack-app`](../modules/slack-app/) module, called once per entry
of the `apps` map (`for_each`). The Terrakube workspace is `slack-apps`.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `slack_apps_kv_path` | `string` | `slack/apps` | KV v2 path under the `config` mount holding the apps map as its JSON payload. |
| `slack_config_token_kv_path` | `string` | `slack/workspace/config` | KV v2 path under the `secrets-external` mount holding the rotated app configuration token (`app_config_token`). |
| `apps` | `map(object)` | `null` | Optional override for the apps map read from OpenBao; set by tests instead of a secret. |

Each `apps` entry — and each entry of the OpenBao JSON payload, which decodes
to the same shape:

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `app_id` | `string` | Required | Slack app ID of the existing app, e.g. `A0EXAMPLE01`. |
| `name` | `string` | Required | Slack app name. |
| `display_name` | `string` | `null` | Bot display name; falls back to `name`. |
| `description` | `string` | `null` | Slack app description. |
| `profile` | `string` | `"socket-agent"` | Scope and event preset of the module: `"socket-agent"` or `"notifier"`. |
| `extra_scopes` | `list(string)` | `[]` | Additional bot OAuth scopes on top of the profile. |
| `extra_events` | `list(string)` | `[]` | Additional bot events on top of the profile. |

The committed [`apps.auto.tfvars.example`](apps.auto.tfvars.example) carries
two fictional entries documenting the override shape.

## Supplying values at run time

Both inputs are read from OpenBao at run time, like the sibling roots: the
hashicorp/vault provider is pinned alongside slackapp, and authentication
comes from the environment. The app configuration token is read through an
`ephemeral "vault_kv_secret_v2"` block so it never lands in state; the apps
map is read through a `data "vault_generic_secret"` block (skipped when the
`apps` override is set) whose `data_json` payload decodes directly to the apps
map; its keys feed `for_each`, so it cannot be an ephemeral read. The two KV paths are plain
(non-sensitive) variables, so they reach the remote run as ordinary
workspace variables.

## Adoption

Apps are created out of band; this root never creates one. The generated
`import` blocks cover every entry of the apps map, so the first apply adopts
each existing app by its `app_id` and later applies skip completed imports.
Importing avoids the module's create path, which stores the returned client
and signing credentials in state.
