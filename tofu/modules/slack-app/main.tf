locals {
  preset_bot_scopes = var.preset == "socket-agent" ? [
    "app_mentions:read",
    "channels:history",
    "chat:write",
    "groups:history",
    "im:history",
    "im:read",
    "im:write",
    "reactions:write",
    ] : var.preset == "notifier" ? [
    "chat:write",
  ] : []

  preset_bot_events = var.preset == "socket-agent" ? [
    "app_mention",
    "message.im",
  ] : []

  effective_bot_scopes  = sort(tolist(setunion(toset(var.bot_scopes), toset(local.preset_bot_scopes))))
  effective_user_scopes = sort(tolist(toset(var.user_scopes)))
  effective_bot_events  = sort(tolist(setunion(toset(var.bot_events), toset(local.preset_bot_events))))
  effective_user_events = sort(tolist(toset(var.user_events)))
  effective_socket_mode = var.preset == "socket-agent" ? true : var.socket_mode
}

check "event_request_url_required" {
  assert {
    condition = local.effective_socket_mode || length(concat(
      local.effective_bot_events,
      local.effective_user_events,
    )) == 0 || trimspace(var.event_request_url == null ? "" : var.event_request_url) != ""
    error_message = "event_request_url must be set when Socket Mode is disabled and events are configured."
  }
}

data "slackapp_manifest" "this" {
  display_information {
    name        = var.name
    description = var.description
  }

  features {
    bot_user {
      display_name  = var.bot_display_name
      always_online = var.always_online
    }

    app_home {
      home_tab_enabled               = var.app_home.home_tab
      messages_tab_enabled           = var.app_home.messages_tab
      messages_tab_read_only_enabled = var.app_home.messages_tab_read_only
    }

    dynamic "slash_command" {
      for_each = var.slash_commands
      iterator = command

      content {
        command       = command.value.command
        description   = command.value.description
        usage_hint    = command.value.usage_hint
        url           = command.value.url
        should_escape = command.value.should_escape
      }
    }
  }

  oauth_config {
    scopes {
      bot  = local.effective_bot_scopes
      user = local.effective_user_scopes
    }
  }

  settings {
    event_subscriptions {
      bot_events  = local.effective_bot_events
      user_events = local.effective_user_events
      request_url = local.effective_socket_mode ? null : var.event_request_url
    }

    interactivity {
      is_enabled  = var.interactivity.enabled
      request_url = var.interactivity.request_url
    }

    org_deploy_enabled     = var.org_deploy
    socket_mode_enabled    = local.effective_socket_mode
    token_rotation_enabled = var.token_rotation
  }
}

resource "slackapp_application" "this" {
  manifest = data.slackapp_manifest.this.json
}
