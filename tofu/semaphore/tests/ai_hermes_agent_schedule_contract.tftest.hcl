run "ai_hermes_agent_schedule" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "ai-hermes-agent = \\{[^}]*?limit\\s*=\\s*\"hermes_agent_group:!converge_manual_only_group\"[^}]*?tags\\s*=\\s*\"hermes_agent\"[^}]*?mutating\\s*=\\s*true[^}]*?schedule_enabled\\s*=\\s*true[^}]*?extra_args\\s*=\\s*\\[\"-e\", \"hermes_agent_cron_drain_timeout_seconds=600\"\\]",
      file("${path.module}/../../../templates-catalog-ai-hermes.tf")
    ))
    error_message = "The Hermes converge template must be scheduled, scoped to hermes_agent_group with the hermes_agent tag, and pass the 600-second drain."
  }

  assert {
    condition     = can(regex("ai-hermes-agent\\s*=\\s*\"13 9 \\* \\* 0\"", file("${path.module}/../../../schedules.tf")))
    error_message = "The Hermes converge must run at 13 9 * * 0, so its restart lands at :28-:43 and nothing else converges beside it."
  }

  assert {
    condition = can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-hermes-agent\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must explicitly allow the Hermes converge as a mutating schedule."
  }
}
