locals {
  preset_bot_scopes = var.preset == "socket-agent" ? [
    "app_mentions:read",
    "assistant:write",
    "channels:history",
    "channels:read",
    "chat:write",
    "groups:history",
    "groups:read",
    "im:history",
    "im:read",
    "im:write",
    "lists:read",
    "lists:write",
    "reactions:read",
    "reactions:write",
    "users:read",
    ] : var.preset == "reader" ? [
    "channels:history",
    "channels:read",
    "groups:history",
    "groups:read",
    "users:read",
    ] : var.preset == "notifier" ? [
    "chat:write",
  ] : []

  preset_bot_events = var.preset == "socket-agent" ? [
    "app_mention",
    "assistant_thread_started",
    "message.channels",
    "message.groups",
    "message.im",
  ] : []

  effective_bot_scopes  = sort(tolist(setunion(toset(var.bot_scopes), toset(local.preset_bot_scopes))))
  effective_user_scopes = sort(tolist(toset(var.user_scopes)))
  effective_bot_events  = sort(tolist(setunion(toset(var.bot_events), toset(local.preset_bot_events))))
  effective_user_events = sort(tolist(toset(var.user_events)))
  effective_socket_mode = var.preset == "socket-agent" ? true : var.socket_mode
  effective_agent_view = var.agent_view != null ? var.agent_view : var.preset == "socket-agent" ? {
    agent_description = var.description == "" ? var.name : var.description
    suggested_prompts = []
  } : null

  display_information = merge(
    {
      name = var.name
    },
    (var.description == null || var.description == "") ? {} : { description = var.description },
    var.background_color == null ? {} : { background_color = var.background_color },
    var.long_description == null ? {} : { long_description = var.long_description },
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
      bot_events = local.effective_bot_events
    },
    length(local.effective_user_events) == 0 ? {} : { user_events = local.effective_user_events },
    local.effective_socket_mode || var.event_request_url == null ? {} : { request_url = var.event_request_url },
  )

  interactivity = merge(
    {
      is_enabled = var.interactivity.enabled
    },
    var.interactivity.request_url == null ? {} : { request_url = var.interactivity.request_url },
  )

  features = merge(
    {
      bot_user = {
        display_name  = var.bot_display_name
        always_online = var.always_online
      }
      app_home = {
        home_tab_enabled               = var.app_home.home_tab
        messages_tab_enabled           = var.app_home.messages_tab
        messages_tab_read_only_enabled = var.app_home.messages_tab_read_only
      }
    },
    length(local.slash_commands) == 0 ? {} : { slash_commands = local.slash_commands },
    local.effective_agent_view == null ? {} : {
      agent_view = {
        agent_description = local.effective_agent_view.agent_description
        suggested_prompts = local.effective_agent_view.suggested_prompts == null ? [] : local.effective_agent_view.suggested_prompts
      }
    },
  )

  # Slack's export omits empty user lists, so emitting them would show as drift.
  oauth_config = {
    scopes = merge(
      { bot = local.effective_bot_scopes },
      length(local.effective_user_scopes) == 0 ? {} : { user = local.effective_user_scopes },
    )
  }

  settings = {
    event_subscriptions    = local.event_subscriptions
    interactivity          = local.interactivity
    org_deploy_enabled     = var.org_deploy
    socket_mode_enabled    = local.effective_socket_mode
    token_rotation_enabled = var.token_rotation
  }

  base_manifest = {
    display_information = local.display_information
    features            = local.features
    oauth_config        = local.oauth_config
    settings            = local.settings
  }

  manifest = merge(
    local.base_manifest,
    var.extra_manifest,
    {
      display_information = merge(local.display_information, try(var.extra_manifest.display_information, {}))
      features            = merge(local.features, try(var.extra_manifest.features, {}))
      oauth_config        = merge(local.oauth_config, try(var.extra_manifest.oauth_config, {}))
      settings            = merge(local.settings, try(var.extra_manifest.settings, {}))
    },
  )
}

resource "slackapp_application" "this" {
  manifest = jsonencode(local.manifest)

  lifecycle {
    precondition {
      condition = local.effective_socket_mode || length(concat(
        local.effective_bot_events,
        local.effective_user_events,
      )) == 0 || trimspace(var.event_request_url == null ? "" : var.event_request_url) != ""
      error_message = "event_request_url must be set when Socket Mode is disabled and events are configured."
    }
  }
}
