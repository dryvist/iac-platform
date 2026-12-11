mock_provider "slackapp" {}

run "socket_agent_merges_bot_scopes_and_events" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    preset           = "socket-agent"
    bot_scopes       = ["users:read"]
  }

  assert {
    condition = jsonencode(sort(tolist(output.effective_bot_scopes))) == jsonencode([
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
    ])
    error_message = "The socket-agent preset and explicit bot scopes form a sorted union."
  }

  assert {
    condition = jsonencode(sort(tolist(output.effective_bot_events))) == jsonencode([
      "app_mention",
      "assistant_thread_started",
      "message.channels",
      "message.groups",
      "message.im",
    ])
    error_message = "The socket-agent preset supplies its bot events."
  }
}

run "socket_agent_emits_default_agent_view" {
  command = plan

  variables {
    name             = "Example Agent"
    description      = "A helpful assistant."
    bot_display_name = "Example Agent"
    preset           = "socket-agent"
  }

  assert {
    condition     = jsondecode(output.manifest_json).features.agent_view.agent_description == "A helpful assistant."
    error_message = "The socket-agent preset uses the app description for its default agent view."
  }

  assert {
    condition     = length(jsondecode(output.manifest_json).features.agent_view.suggested_prompts) == 0
    error_message = "The default socket-agent view has no suggested prompts."
  }
}

run "socket_agent_uses_app_name_for_empty_description" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    preset           = "socket-agent"
  }

  assert {
    condition     = jsondecode(output.manifest_json).features.agent_view.agent_description == "Example Agent"
    error_message = "The socket-agent preset uses the app name when its description is empty."
  }
}

run "explicit_agent_view_wins" {
  command = plan

  variables {
    name             = "Example Agent"
    description      = "The app description."
    bot_display_name = "Example Agent"
    preset           = "socket-agent"
    agent_view = {
      agent_description = "The explicit agent description."
      suggested_prompts = [{
        title   = "Start here"
        message = "Help me get started."
      }]
    }
  }

  assert {
    condition     = jsondecode(output.manifest_json).features.agent_view.agent_description == "The explicit agent description."
    error_message = "An explicit agent view overrides the socket-agent default."
  }

  assert {
    condition = jsonencode(jsondecode(output.manifest_json).features.agent_view.suggested_prompts) == jsonencode([{
      title   = "Start here"
      message = "Help me get started."
    }])
    error_message = "The explicit suggested prompts are preserved."
  }
}

run "reader_preset_scopes" {
  command = plan

  variables {
    name             = "Example Reader"
    bot_display_name = "Example Reader"
    preset           = "reader"
    socket_mode      = false
  }

  assert {
    condition = jsonencode(sort(tolist(output.effective_bot_scopes))) == jsonencode([
      "channels:history",
      "channels:read",
      "groups:history",
      "groups:read",
      "users:read",
    ])
    error_message = "The reader preset supplies exactly its default bot scopes."
  }

  assert {
    condition     = length(output.effective_bot_events) == 0 && length(jsondecode(output.manifest_json).settings.event_subscriptions.bot_events) == 0
    error_message = "The reader preset configures no bot events."
  }

  assert {
    condition     = jsondecode(output.manifest_json).settings.socket_mode_enabled == false
    error_message = "The reader preset follows the socket_mode input."
  }
}

run "notifier_sets_minimal_scope_without_events" {
  command = plan

  variables {
    name             = "Example Notifier"
    bot_display_name = "Example Notifier"
    preset           = "notifier"
  }

  assert {
    condition     = output.effective_bot_scopes == tolist(["chat:write"])
    error_message = "The notifier preset requests only chat:write."
  }

  assert {
    condition     = length(output.effective_bot_events) == 0
    error_message = "The notifier preset configures no bot events."
  }
}

run "events_without_socket_mode_require_a_request_url" {
  command = plan

  variables {
    name             = "Example Events App"
    bot_display_name = "Example Events App"
    socket_mode      = false
    bot_events       = ["app_mention"]
  }

  expect_failures = [slackapp_application.this]
}

run "unknown_preset_is_rejected" {
  command = plan

  variables {
    name             = "Example App"
    bot_display_name = "Example App"
    preset           = "bogus"
  }

  expect_failures = [var.preset]
}

run "agent_view_is_emitted" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    agent_view = {
      agent_description = "Chat in threads."
    }
  }

  assert {
    condition     = jsondecode(output.manifest_json).features.agent_view.agent_description == "Chat in threads."
    error_message = "The agent view preserves its description."
  }

  assert {
    condition     = length(jsondecode(output.manifest_json).features.agent_view.suggested_prompts) == 0
    error_message = "The agent view emits an empty suggested_prompts list when none are configured."
  }
}

run "null_keys_are_omitted" {
  command = plan

  variables {
    name             = "Example App"
    bot_display_name = "Example App"
    slash_commands = [{
      command     = "/example"
      description = "Example command."
    }]
  }

  assert {
    condition     = !can(jsondecode(output.manifest_json).settings.event_subscriptions.request_url)
    error_message = "Socket Mode omits the Events API request URL."
  }

  assert {
    condition     = !can(jsondecode(output.manifest_json).features.slash_commands[0].url)
    error_message = "Slash commands omit an unset request URL."
  }
}

run "empty_user_lists_and_commands_are_omitted" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    preset           = "socket-agent"
  }

  assert {
    condition     = !can(jsondecode(output.manifest_json).oauth_config.scopes.user) && !can(jsondecode(output.manifest_json).settings.event_subscriptions.user_events) && !can(jsondecode(output.manifest_json).features.slash_commands)
    error_message = "Empty user scopes, user events and slash commands are left out, as Slack's export leaves them out."
  }
}
