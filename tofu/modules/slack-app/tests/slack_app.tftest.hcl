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
    condition = output.effective_bot_scopes == tolist([
      "app_mentions:read",
      "channels:history",
      "chat:write",
      "groups:history",
      "im:history",
      "im:read",
      "im:write",
      "reactions:write",
      "users:read",
    ])
    error_message = "The socket-agent preset and explicit bot scopes form a sorted union."
  }

  assert {
    condition     = output.effective_bot_events == tolist(["app_mention", "message.im"])
    error_message = "The socket-agent preset supplies its bot events."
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

  expect_failures = [check.event_request_url_required]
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
