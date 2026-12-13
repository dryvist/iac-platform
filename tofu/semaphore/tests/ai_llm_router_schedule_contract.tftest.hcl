run "ai_llm_router_schedule" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "ai-llm-router = \\{[^}]*?limit\\s*=\\s*\"llm_router_group\"[^}]*?tags\\s*=\\s*\"llm_router\"[^}]*?mutating\\s*=\\s*true[^}]*?schedule_enabled\\s*=\\s*true",
      file("${path.module}/../../../templates-catalog-ai.tf")
    ))
    error_message = "The router converge template must be scheduled and scoped to llm_router_group with the llm_router tag."
  }

  assert {
    condition     = can(regex("ai-llm-router\\s*=\\s*\"29 7 \\* \\* \\*\"", file("${path.module}/../../../schedules.tf")))
    error_message = "The router converge must run daily at 29 7 * * *."
  }

  assert {
    condition = can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"ai-llm-router\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The schedule guard must explicitly allow the router converge as a mutating schedule."
  }
}
