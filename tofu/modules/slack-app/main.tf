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

  display_information = merge(
    {
      name = var.name
    },
    var.description == "" ? {} : { description = var.description },
  )

  slash_commands = [
    for command in var.slash_commands : merge(
      {
        command       = command.command
        description   = command.description
        should_escape = command.should_escape
      },
      command.usage_hint == null ? {} : { usage_hint = command.usage_hint },
      command.url == null ? {} : { url = command.url },
    )
  ]

  event_subscriptions = merge(
    {
      bot_events  = local.effective_bot_events
      user_events = local.effective_user_events
    },
    local.effective_socket_mode || var.event_request_url == null ? {} : { request_url = var.event_request_url },
  )

  interactivity = merge(
    {
      is_enabled = var.interactivity.enabled
    },
    var.interactivity.request_url == null ? {} : { request_url = var.interactivity.request_url },
  )

  manifest = {
    display_information = local.display_information
    features = {
      bot_user = {
        display_name  = var.bot_display_name
        always_online = var.always_online
      }
      app_home = {
        home_tab_enabled               = var.app_home.home_tab
        messages_tab_enabled           = var.app_home.messages_tab
        messages_tab_read_only_enabled = var.app_home.messages_tab_read_only
      }
      slash_commands = local.slash_commands
    }
    oauth_config = {
      scopes = {
        bot  = local.effective_bot_scopes
        user = local.effective_user_scopes
      }
    }
    settings = {
      event_subscriptions    = local.event_subscriptions
      interactivity          = local.interactivity
      org_deploy_enabled     = var.org_deploy
      socket_mode_enabled    = local.effective_socket_mode
      token_rotation_enabled = var.token_rotation
    }
  }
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

resource "slackapp_application" "this" {
  manifest = jsonencode(local.manifest)
}
