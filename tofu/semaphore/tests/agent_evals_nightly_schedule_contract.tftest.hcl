run "agent_evals_nightly_schedule_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = alltrue([
      can(regex(
        "agent-evals-nightly = \\{[^}]*?repository\\s*=\\s*\"ansible-proxmox-ai\"[^}]*?playbook\\s*=\\s*\"playbooks/agent-evals-nightly.yml\"[^}]*?limit\\s*=\\s*\"localhost\"[^}]*?mutating\\s*=\\s*true[^}]*?schedule_enabled\\s*=\\s*true",
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
      )),
      can(regex(
        "agent-evals-weekly = \\{[^}]*?repository\\s*=\\s*\"ansible-proxmox-ai\"[^}]*?playbook\\s*=\\s*\"playbooks/agent-evals-nightly.yml\"[^}]*?limit\\s*=\\s*\"localhost\"[^}]*?mutating\\s*=\\s*true[^}]*?schedule_enabled\\s*=\\s*true",
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
      )),
      can(regex(
        "ansible-proxmox-ai\\s*=\\s*\"ai\"",
        file("${path.module}/../../../project.tf")
      )),
      strcontains(
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf"),
        "Runs the nightly agent eval matrix; results go to Splunk."
      ),
      strcontains(
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf"),
        "Runs the weekly agent eval pass (4 runs on the production model); results go to Splunk. The 10-run acceptance proof is a manual campaign."
      ),
      strcontains(
        file("${path.module}/../../../templates-catalog.tf"),
        "local.ansible_templates_ai_scheduled"
      ),
    ])
    error_message = "The nightly and weekly agent eval templates must use the same AI repository and project; the weekly template must preserve the local-only run settings."
  }

  assert {
    condition = alltrue([
      can(regex(
        "agent-evals-nightly\\s*=\\s*\"19 4 \\* \\* 1-6\"",
        file("${path.module}/../../../schedules.tf")
      )),
      can(regex(
        "agent-evals-weekly\\s*=\\s*\"23 5 \\* \\* 6\"",
        file("${path.module}/../../../schedules.tf")
      )),
      can(regex(
        "scheduled_mutating_templates = \\[[^\\]]*\"agent-evals-nightly\"",
        file("${path.module}/../../../schedules.tf")
      )),
      can(regex(
        "scheduled_mutating_templates = \\[[^\\]]*\"agent-evals-weekly\"",
        file("${path.module}/../../../schedules.tf")
      )),
    ])
    error_message = "The nightly and weekly agent eval schedules must use their UTC crons and appear in the mutating schedule allowlist."
  }

  assert {
    condition = alltrue([
      can(regex(
        "agent-evals-nightly = \\{[^}]*?rail_sec\\s*=\\s*3300",
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
      )),
      can(regex(
        "agent-evals-weekly = \\{[^}]*?rail_sec\\s*=\\s*3300",
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
      )),
      can(regex(
        "agent-evals-weekly = \\{[^}]*?extra_args\\s*=\\s*\\[\\s*\"--extra-vars\"\\s*,\\s*\"agent_evals_mode=weekly\"\\s*,?\\s*\\]",
        file("${path.module}/../../../templates-catalog-ai-scheduled.tf")
      )),
    ])
    error_message = "Both agent eval templates must request a 3300-second rail and the weekly template must pass agent_evals_mode=weekly."
  }

  assert {
    condition = alltrue([
      can(regex(
        "ansible-proxmox-ai\\s*=\\s*\"ai\"",
        file("${path.module}/../../../project.tf")
      )),
      can(regex(
        "(?m)^\\s*project_max_parallel_tasks\\s*=\\s*merge\\(\\{ for p in local\\.semaphore_project_names : p => 1 \\}, \\{ ai = 2, apps = 3 \\}\\)\\s*(?:#.*)?$",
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
    error_message = "The agent eval template must use the ai project, whose max_parallel_tasks cap is 2."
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
