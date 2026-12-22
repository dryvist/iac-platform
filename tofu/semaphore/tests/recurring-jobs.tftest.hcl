# Recurring status posts share local.status_posts and its template and schedule
# resources. The pull-request census uses the same status-post playbook, and
# the schedule guard cron map stays separate from these gated schedules.

run "recurring_jobs_enabled_defaults_false" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "variable \\\"recurring_jobs_enabled\\\" \\{[^{}]*type\\s*=\\s*bool",
      file("${path.module}/../../../variables.tf")
    ))
    error_message = "recurring_jobs_enabled must be a bool."
  }

  assert {
    condition = can(regex(
      "variable \\\"recurring_jobs_enabled\\\" \\{[^{}]*default\\s*=\\s*false",
      file("${path.module}/../../../variables.tf")
    ))
    error_message = "recurring_jobs_enabled must default to false so merging and applying this configuration creates every gated schedule disabled."
  }
}

run "status_post_pull_request_template_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = alltrue([
      can(regex(
        "\\\"pull-request\\\"\\s*=\\s*format\\(\\\"53 %d \\* \\* \\*\\\", local[.]status_post_daily_hour\\)",
        file("${path.module}/../../../templates-status-post.tf")
      )),
      can(regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{\\s*for_each\\s*=\\s*local[.]status_posts",
        file("${path.module}/../../../templates-status-post.tf")
      )),
    ])
    error_message = "The pull-request status post must be a key in the shared status_posts template map at minute 53 of the daily hour."
  }

  assert {
    condition = can(regex(
      "name\\s*=\\s*\\\"status-post-[$][{]each[.]key[}]\\\"",
      regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../templates-status-post.tf")
      )[0]
    ))
    error_message = "The shared template name must resolve to status-post-pull-request for the pull-request map key."
  }

  assert {
    condition = can(regex(
      "app\\s*=\\s*\\\"bash\\\"[\\s\\S]*?playbook\\s*=\\s*\\\"semaphore-run-ansible[.]sh\\\"",
      regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../templates-status-post.tf")
      )[0]
    ))
    error_message = "The pull-request status post must use the bash template and semaphore-run-ansible.sh wrapper."
  }

  assert {
    condition = can(regex(
      "arguments\\s*=\\s*\\[\\s*\\\"\\./scripts/run-ansible\\.sh\\\", \\\"playbooks/status-post\\.yml\\\",\\s*\\\"-i\\\", \\\"localhost,\\\",\\s*\\\"--limit\\\", \\\"localhost\\\",\\s*\\\"-e\\\", \\\"status_post=[$][{]each[.]key[}]\\\",?\\s*\\]",
      regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../templates-status-post.tf")
      )[0]
    ))
    error_message = "The shared template must pass exactly playbooks/status-post.yml with localhost inventory and -e status_post=<key>."
  }

  assert {
    condition = !can(regex(
      "(?i)(token|secret|password|api[_-]?key|ghp_|github_pat_)",
      regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../templates-status-post.tf")
      )[0]
    ))
    error_message = "The shared status-post template declaration must stay secret-free."
  }

  assert {
    condition = can(regex(
      "view_id\\s*=\\s*semaphoreui_project_view[.]each\\[\\\"apps/deployed\\\"\\][.]id",
      regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../templates-status-post.tf")
      )[0]
    ))
    error_message = "The pull-request status post must use the deployed-ref view."
  }

  assert {
    condition = alltrue([
      can(regex(
        "repository_id\\s*=\\s*semaphoreui_project_inventory[.]homelab_tofu\\[\\\"apps\\\"\\][.]file[.]repository_id",
        regex(
          "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
      can(regex(
        "inventory_id\\s*=\\s*semaphoreui_project_inventory[.]homelab_tofu\\[\\\"apps\\\"\\][.]id",
        regex(
          "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
      can(regex(
        "environment_id\\s*=\\s*semaphoreui_project_environment[.]homelab\\[\\\"apps\\\"\\][.]id",
        regex(
          "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
    ])
    error_message = "The pull-request status post must use the apps repository, inventory, and environment."
  }

  assert {
    condition = alltrue([
      can(regex(
        "allow_override_args_in_task\\s*=\\s*false",
        regex(
          "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
      can(regex(
        "suppress_success_alerts\\s*=\\s*true",
        regex(
          "resource \\\"semaphoreui_project_template\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
    ])
    error_message = "The pull-request status post must disallow task argument overrides and suppress success alerts; failures still alert."
  }
}

run "status_post_pull_request_schedule_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "cron_format\\s*=\\s*each[.]value",
      regex(
        "resource \\\"semaphoreui_project_schedule\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../templates-status-post.tf")
      )[0]
      )) && can(regex(
      "\\\"pull-request\\\"\\s*=\\s*format\\(\\\"53 %d \\* \\* \\*\\\", local[.]status_post_daily_hour\\)",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "The pull-request schedule must use its map cron at minute 53 of the daily hour."
  }

  assert {
    condition = tonumber(regex(
      "\\\"pull-request\\\"\\s*=\\s*format\\(\\\"([0-9]+) %d \\* \\* \\*\\\", local[.]status_post_daily_hour\\)",
      file("${path.module}/../../../templates-status-post.tf")
    )[0]) % 2 == 1
    error_message = "The pull-request daily minute must be odd."
  }

  assert {
    condition = !contains([0, 15, 30, 45], tonumber(regex(
      "\\\"pull-request\\\"\\s*=\\s*format\\(\\\"([0-9]+) %d \\* \\* \\*\\\", local[.]status_post_daily_hour\\)",
      file("${path.module}/../../../templates-status-post.tf")
    )[0]))
    error_message = "The pull-request daily minute must sit off the quarter-hour marks."
  }

  assert {
    condition = alltrue([
      can(regex(
        "for_each\\s*=\\s*local[.]status_posts",
        regex(
          "resource \\\"semaphoreui_project_schedule\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
      can(regex(
        "enabled\\s*=\\s*var[.]recurring_jobs_enabled",
        regex(
          "resource \\\"semaphoreui_project_schedule\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
    ])
    error_message = "The pull-request schedule must iterate the shared map and use recurring_jobs_enabled, not a hardcoded setting."
  }

  assert {
    condition = alltrue([
      can(regex(
        "project_id\\s*=\\s*semaphoreui_project_template[.]status_post\\[each[.]key\\][.]project_id",
        regex(
          "resource \\\"semaphoreui_project_schedule\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
      can(regex(
        "template_id\\s*=\\s*semaphoreui_project_template[.]status_post\\[each[.]key\\][.]id",
        regex(
          "resource \\\"semaphoreui_project_schedule\\\" \\\"status_post\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../templates-status-post.tf")
        )[0]
      )),
    ])
    error_message = "The pull-request schedule must bind the template with the same status_posts key."
  }
}

run "recurring_jobs_enabled_gates_only_status_posts" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = length(regexall(
      "var[.]recurring_jobs_enabled",
      file("${path.module}/../../../templates-status-post.tf")
    )) == 1
    error_message = "recurring_jobs_enabled must appear exactly once on the shared status-post schedule."
  }

  assert {
    condition = !can(regex(
      "var[.]recurring_jobs_enabled",
      regex(
        "resource \\\"semaphoreui_project_schedule\\\" \\\"pr_reconcile_dispatch\\\" \\{([\\s\\S]*?\\n\\})",
        file("${path.module}/../../../schedules.tf")
      )[0]
    ))
    error_message = "pr_reconcile_dispatch's schedule must stay literal; the gate applies only to the shared status-post schedule."
  }

  assert {
    condition = alltrue([
      can(regex(
        "cron_format\\s*=\\s*\\\"7-52/15 \\* \\* \\* \\*\\\"",
        regex(
          "resource \\\"semaphoreui_project_schedule\\\" \\\"pr_reconcile_dispatch\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../schedules.tf")
        )[0]
      )),
      can(regex(
        "enabled\\s*=\\s*true",
        regex(
          "resource \\\"semaphoreui_project_schedule\\\" \\\"pr_reconcile_dispatch\\\" \\{([\\s\\S]*?\\n\\})",
          file("${path.module}/../../../schedules.tf")
        )[0]
      )),
    ])
    error_message = "pr_reconcile_dispatch's cron and enabled = true must stay unchanged."
  }

  assert {
    condition = !can(regex(
      "(?:\\\"pull-request\\\"\\s*=|status-post-pull-request)",
      regex(
        "schedule_crons\\s*=\\s*\\{([^}]*)\\}",
        file("${path.module}/../../../schedules.tf")
      )[0]
    ))
    error_message = "The schedule guard cron map must stay disjoint from the pull-request status-post schedule."
  }
}
