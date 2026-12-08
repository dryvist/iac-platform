# Slack app module

This module declares one Slack app from a small set of inputs. It renders the app manifest and manages the app with the `slackapp_application` resource. The caller configures the Slack provider and supplies its app configuration token.

The module uses the OpenTofu registry address `yumemi-inc/slackapp` at `~> 0.5`.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | Required | Slack app name. |
| `description` | `string` | `""` | Slack app description. |
| `bot_display_name` | `string` | Required | Bot display name. |
| `always_online` | `bool` | `false` | Whether the bot always appears online. |
| `preset` | `string` | `null` | Optional `socket-agent` or `notifier` preset. |
| `bot_scopes` | `list(string)` | `[]` | Additional bot OAuth scopes. |
| `user_scopes` | `list(string)` | `[]` | User OAuth scopes. |
| `bot_events` | `list(string)` | `[]` | Additional bot events. |
| `user_events` | `list(string)` | `[]` | User events. |
| `socket_mode` | `bool` | `true` | Whether Socket Mode is enabled. `socket-agent` always enables it. |
| `event_request_url` | `string` | `null` | Events API request URL when Socket Mode is disabled and events are configured. |
| `interactivity` | `object({ enabled = bool, request_url = optional(string) })` | `{ enabled = false }` | Interactivity settings. |
| `slash_commands` | `list(object({ command = string, description = string, usage_hint = optional(string), url = optional(string), should_escape = optional(bool, false) }))` | `[]` | Slash commands to configure. |
| `app_home` | `object({ home_tab = optional(bool, false), messages_tab = optional(bool, true), messages_tab_read_only = optional(bool, false) })` | `{}` | App Home tab settings. |
| `org_deploy` | `bool` | `false` | Whether organization-wide deployment is enabled. |
| `token_rotation` | `bool` | `false` | Whether token rotation is enabled. |

The `socket-agent` preset adds `app_mentions:read`, `channels:history`, `chat:write`, `groups:history`, `im:history`, `im:read`, `im:write`, and `reactions:write`, and subscribes to `app_mention` and `message.im`. The `notifier` preset adds `chat:write` and no events. Preset values merge with explicit bot scopes and events as sorted, deduplicated lists.

## Outputs

| Name | Description |
| --- | --- |
| `app_id` | Slack app ID. |
| `manifest_json` | Rendered app manifest JSON. |
| `effective_bot_scopes` | Sorted, deduplicated bot OAuth scopes. |
| `effective_bot_events` | Sorted, deduplicated bot events. |

## Example

The caller configures the provider and retrieves the app configuration token through an ephemeral Vault secret:

```hcl
terraform {
  required_providers {
    slackapp = {
      source  = "yumemi-inc/slackapp"
      version = "~> 0.5"
    }
    vault = {
      source = "hashicorp/vault"
    }
  }
}

provider "vault" {}

ephemeral "vault_kv_secret_v2" "slack_app" {
  mount = "secrets-external"
  name  = "slack/workspace/config"
}

provider "slackapp" {
  app_configuration_token = ephemeral.vault_kv_secret_v2.slack_app.data.app_config_token
}

module "example-agent" {
  source           = "./tofu/modules/slack-app"
  name             = "Example Agent"
  bot_display_name = "Example Agent"
  preset           = "socket-agent"
}
```

Create new Slack apps outside OpenTofu, then import them into `module.example-agent.slackapp_application.this` before planning or applying. When the provider creates an app, Slack returns client and signing credentials that the provider stores in sensitive state attributes. Importing the app avoids that create path, so those credentials do not enter state.
