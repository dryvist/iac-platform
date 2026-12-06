run "ai_hermes_agent_schedule" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "ai-hermes-agent-wave-1 = \\{[^{}]*?limit\\s*=\\s*\"converge_wave_1_group:!converge_manual_only_group\"\\s*tags\\s*=\\s*\"hermes_agent\"\\s*mutating\\s*=\\s*true\\s*schedule_enabled\\s*=\\s*true\\s*deployed_only\\s*=\\s*true[^{}]*?extra_args\\s*=\\s*\\[\"-e\", \"hermes_agent_cron_drain_timeout_seconds=600\"\\]",
      file("${path.module}/../../../templates-catalog-ai-hermes.tf")
    ))
    error_message = "ai-hermes-agent-wave-1 must be a deployed-only schedule limited to converge_wave_1_group:!converge_manual_only_group, with the hermes_agent tag and the 600-second drain."
  }

  assert {
    condition     = can(regex("ai-hermes-agent-wave-1\\s*=\\s*\"13 9 \\* \\* 0\"", file("${path.module}/../../../schedules.tf")))
    error_message = "ai-hermes-agent-wave-1 must run at 13 9 * * 0."
  }

  assert {
    condition = can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-hermes-agent-wave-1\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must explicitly allow ai-hermes-agent-wave-1 as a mutating schedule."
  }

  assert {
    condition = can(regex(
      "ai-hermes-agent-wave-2 = \\{[^{}]*?limit\\s*=\\s*\"converge_wave_2_group:!converge_manual_only_group\"\\s*tags\\s*=\\s*\"hermes_agent\"\\s*mutating\\s*=\\s*true\\s*schedule_enabled\\s*=\\s*true\\s*deployed_only\\s*=\\s*true[^{}]*?extra_args\\s*=\\s*\\[\"-e\", \"hermes_agent_cron_drain_timeout_seconds=600\"\\]",
      file("${path.module}/../../../templates-catalog-ai-hermes.tf")
    ))
    error_message = "ai-hermes-agent-wave-2 must be a deployed-only schedule limited to converge_wave_2_group:!converge_manual_only_group, with the hermes_agent tag and the 600-second drain."
  }

  assert {
    condition     = can(regex("ai-hermes-agent-wave-2\\s*=\\s*\"28 10 \\* \\* 0\"", file("${path.module}/../../../schedules.tf")))
    error_message = "ai-hermes-agent-wave-2 must run at 28 10 * * 0."
  }

  assert {
    condition = can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-hermes-agent-wave-2\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must explicitly allow ai-hermes-agent-wave-2 as a mutating schedule."
  }

  assert {
    condition = can(regex(
      "ai-hermes-agent-wave-3 = \\{[^{}]*?limit\\s*=\\s*\"converge_wave_3_group:!converge_manual_only_group\"\\s*tags\\s*=\\s*\"hermes_agent\"\\s*mutating\\s*=\\s*true\\s*schedule_enabled\\s*=\\s*true\\s*deployed_only\\s*=\\s*true[^{}]*?extra_args\\s*=\\s*\\[\"-e\", \"hermes_agent_cron_drain_timeout_seconds=600\"\\]",
      file("${path.module}/../../../templates-catalog-ai-hermes.tf")
    ))
    error_message = "ai-hermes-agent-wave-3 must be a deployed-only schedule limited to converge_wave_3_group:!converge_manual_only_group, with the hermes_agent tag and the 600-second drain."
  }

  assert {
    condition     = can(regex("ai-hermes-agent-wave-3\\s*=\\s*\"43 11 \\* \\* 0\"", file("${path.module}/../../../schedules.tf")))
    error_message = "ai-hermes-agent-wave-3 must run at 43 11 * * 0."
  }

  assert {
    condition = can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-hermes-agent-wave-3\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must explicitly allow ai-hermes-agent-wave-3 as a mutating schedule."
  }

  assert {
    condition = can(regex(
      "ai-hermes-agent-wave-rest = \\{[^{}]*?limit\\s*=\\s*\"hermes_agent_group:!converge_wave_1_group:!converge_wave_2_group:!converge_wave_3_group:!converge_manual_only_group\"\\s*tags\\s*=\\s*\"hermes_agent\"\\s*mutating\\s*=\\s*true\\s*schedule_enabled\\s*=\\s*true\\s*deployed_only\\s*=\\s*true[^{}]*?extra_args\\s*=\\s*\\[\"-e\", \"hermes_agent_cron_drain_timeout_seconds=600\"\\]",
      file("${path.module}/../../../templates-catalog-ai-hermes.tf")
    ))
    error_message = "ai-hermes-agent-wave-rest must be a deployed-only schedule limited to hermes_agent_group:!converge_wave_1_group:!converge_wave_2_group:!converge_wave_3_group:!converge_manual_only_group, with the hermes_agent tag and the 600-second drain."
  }

  assert {
    condition     = can(regex("ai-hermes-agent-wave-rest\\s*=\\s*\"58 12 \\* \\* 0\"", file("${path.module}/../../../schedules.tf")))
    error_message = "ai-hermes-agent-wave-rest must run at 58 12 * * 0."
  }

  assert {
    condition = can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-hermes-agent-wave-rest\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must explicitly allow ai-hermes-agent-wave-rest as a mutating schedule."
  }

  assert {
    condition     = alltrue([for m in regexall("limit\\s*=\\s*\"([^\"]*)\"", file("${path.module}/../../../templates-catalog-ai-hermes.tf")) : strcontains(m[0], "!converge_manual_only_group")])
    error_message = "Every Hermes template limit must exclude converge_manual_only_group, so an unscoped run never reaches a converge-manual-only guest."
  }
}
