run "agent_evals_nightly_schedule_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "agent-evals-nightly = \\{[\\s\\S]*?repository\\s*=\\s*\"ansible-proxmox-ai\"[\\s\\S]*?playbook\\s*=\\s*\"playbooks/agent-evals-nightly.yml\"[\\s\\S]*?limit\\s*=\\s*\"localhost\"[\\s\\S]*?mutating\\s*=\\s*true[\\s\\S]*?schedule_enabled\\s*=\\s*true",
      file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
      )) && strcontains(
      file("${path.module}/../../../templates-catalog-ai-scheduled.tf"),
      "Runs the nightly agent eval matrix and the Sunday acceptance bar; results go to Splunk."
      ) && strcontains(
      file("${path.module}/../../../templates-catalog.tf"),
      "local.ansible_templates_ai_scheduled"
    )
    error_message = "The scheduled agent eval template must run its released AI repository playbook on localhost under the repository inventory."
  }

  assert {
    condition = can(regex(
      "agent-evals-nightly\\s*=\\s*\"19 4 \\* \\* \\*\"",
      file("${path.module}/../../../schedules.tf")
      )) && can(regex(
      "scheduled_mutating_templates = \\[[^\\]]*\"agent-evals-nightly\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The nightly agent eval schedule must use its UTC cron and appear in the mutating schedule allowlist."
  }

  assert {
    condition = alltrue([
      can(regex(
        "ansible-proxmox-ai\\s*=\\s*\"ai\"",
        file("${path.module}/../../../project.tf")
      )),
      can(regex(
        "(?m)^\\s*ai\\s*=\\s*1\\s*(?:#.*)?$",
        file("${path.module}/../../../project.tf")
      )),
      strcontains(
        file("${path.module}/../../../project.tf"),
        "max_parallel_tasks = local.project_max_parallel_tasks[each.value]"
      ),
      strcontains(
        file("${path.module}/../../../templates.tf"),
        "project_id     = semaphoreui_project.each[each.value.project].id"
      ),
    ])
    error_message = "The agent eval template must use the ai project, whose max_parallel_tasks cap is 1."
  }

  assert {
    condition = strcontains(
      file("${path.module}/../../../templates.tf"),
      "each.value.limit == \"localhost\" ? \"localhost\" : \"$${each.value.limit},localhost\""
      ) && strcontains(
      file("${path.module}/../../../templates.tf"),
      "t.limit == \"localhost\""
    )
    error_message = "A local-only catalog limit must reach the wrapper once without weakening other host-limit checks."
  }
}
