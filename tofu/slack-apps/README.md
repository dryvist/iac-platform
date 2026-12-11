# Slack apps root

This root manages every Slack app through the reusable
[`tofu/modules/slack-app`](../modules/slack-app/) module, called once per entry
of the `apps` map (`for_each`). The Terrakube workspace is `slack-apps`.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `slack_app_configuration_token` | `string` (sensitive) | Required | App configuration token the slackapp provider authenticates with. |
| `apps` | `map(object)` | Required | The Slack apps to manage, keyed by a short app slug. |

Each `apps` entry:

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
two fictional entries. `terraform.tfvars` and `apps.auto.tfvars` are
gitignored.

## Supplying values at run time

The apps map and the app configuration token come from the secret store at run
time — never from committed files and never as workspace variables. `tofu`
reads them through the standard variable channels (`TF_VAR_*` / `*.tfvars`
rendered next to the configuration) once the store values are loaded into the
environment.

## Adoption

Apps are created out of band; this root never creates one. The generated
`import` blocks cover every entry of `apps`, so the first apply adopts each
existing app by its `app_id` and later applies skip completed imports.
Importing avoids the module's create path, which stores the returned client
and signing credentials in state.
