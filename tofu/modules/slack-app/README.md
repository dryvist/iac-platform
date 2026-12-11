# Slack app module

This module declares one Slack app from a small set of inputs. It renders the app manifest
and manages the app with the `slackapp_application` resource. The caller configures the
Slack provider and supplies its app configuration token.

Keep per-app values outside this repository. Supply them at run time from a secret or
configuration store, and never commit them.

The module uses the OpenTofu registry address `yumemi-inc/slackapp` at `~> 0.5`.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | Required | Slack app name. |
| `description` | `string` | `""` | Slack app description. |
| `background_color` | `string` | `null` | Optional six-digit hexadecimal background color in `#RRGGBB` format. |
| `long_description` | `string` | `null` | Optional long description shown for the Slack app. |
| `bot_display_name` | `string` | Required | Bot display name. |
| `always_online` | `bool` | `false` | Whether the bot always appears online. |
| `preset` | `string` | `null` | Optional `socket-agent`, `reader`, or `notifier` preset. |
| `bot_scopes` | `list(string)` | `[]` | Additional bot OAuth scopes. |
| `user_scopes` | `list(string)` | `[]` | User OAuth scopes. |
| `bot_events` | `list(string)` | `[]` | Additional bot events. |
| `user_events` | `list(string)` | `[]` | User events. |
| `socket_mode` | `bool` | `true` | Whether Socket Mode is enabled. `socket-agent` always enables it. |
| `event_request_url` | `string` | `null` | Events API request URL when Socket Mode is disabled and events are configured. |
| `interactivity` | `object({ enabled = bool, request_url = optional(string) })` | `{ enabled = false }` | Interactivity settings. |
| `slash_commands` | `list(object)` | `[]` | Commands use `command`, `description`, and optional `usage_hint`, `url`, and `should_escape` fields. |
| `app_home` | `object` | `{}` | Home, messages, and read-only messages tab flags. |
| `agent_view` | `object` | `null` | Optional Slack agent view and suggested prompts (default `[]`). The `socket-agent` preset supplies an agent view when this is omitted. |
| `extra_manifest` | `any` | `{}` | Escape hatch for unmodeled top-level Slack manifest fields; supplied section keys merge over module-generated fields. |
| `org_deploy` | `bool` | `false` | Whether organization-wide deployment is enabled. |
| `token_rotation` | `bool` | `false` | Whether token rotation is enabled. |

The `socket-agent` preset adds `app_mentions:read`, `assistant:write`, `channels:history`,
`channels:read`, `chat:write`, `groups:history`, `groups:read`, `im:history`, `im:read`,
`im:write`, `lists:read`, `lists:write`, `reactions:read`, `reactions:write`, and
`users:read`. It subscribes to `app_mention`, `assistant_thread_started`, `message.channels`,
`message.groups`, and `message.im`. When `agent_view` is omitted, it uses the app description
as the agent description, or the app name when the description is empty, and supplies no
suggested prompts.

The `reader` preset adds `channels:history`, `channels:read`, `groups:history`, `groups:read`,
and `users:read`, and it configures no bot events. Its Socket Mode setting follows
`socket_mode`. The `notifier` preset adds `chat:write` and no bot events. The `socket-agent`
preset enables Socket Mode. Preset values merge with explicit bot scopes and events as sorted,
deduplicated lists.

## Outputs

| Name | Description |
| --- | --- |
| `app_id` | Slack app ID. |
| `manifest_json` | Rendered app manifest JSON. |
| `effective_bot_scopes` | Sorted, deduplicated bot OAuth scopes. |
| `effective_bot_events` | Sorted, deduplicated bot events. |

## Example

The caller configures the provider and retrieves the app configuration token from a secret or
configuration store at run time. The module source uses a reusable Git address; pin `ref` to a
tag or commit. The example values are placeholders and do not belong in a committed caller config.

```hcl
terraform {
  required_providers {
    slackapp = {
      source  = "yumemi-inc/slackapp"
      version = "~> 0.5"
    }
  }
}

variable "slack_app_configuration_token" {
  type      = string
  sensitive = true
}

provider "slackapp" {
  app_configuration_token = var.slack_app_configuration_token
}

module "example-agent" {
  source           = "git::https://github.com/dryvist/iac-platform.git//tofu/modules/slack-app?ref=<tag-or-commit>"
  name             = "Example Agent"
  bot_display_name = "Example Agent"
  preset           = "socket-agent"
}
```

Create new Slack apps outside OpenTofu, then import them into
`module.example-agent.slackapp_application.this` before planning or applying. When the
provider creates an app, Slack returns client and signing credentials that the provider
stores in sensitive state attributes. Importing the app avoids that create path, so those
credentials do not enter state.
