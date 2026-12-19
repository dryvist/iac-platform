# Status posts: one template and one schedule per entry of local.status_posts,
# each selecting its post with -e status_post=<key>, on the deployed ref, with
# the schedule gated by recurring_jobs_enabled. The tracker, daily GPU summary,
# and pull-request census run once a day on odd minutes; the gpu post runs
# hourly around the clock.

run "status_post_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }


  assert {
    condition = can(regex(
      "arguments\\s*=\\s*\\[\\s*\"\\./scripts/run-ansible\\.sh\", \"playbooks/status-post\\.yml\",\\s*\"-i\", \"localhost,\",\\s*\"--limit\", \"localhost\",\\s*\"-e\", \"status_post=\\$\\{each\\.key\\}\",?\\s*\\]",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "status_post must pass exactly playbooks/status-post.yml with -i localhost, --limit localhost and -e status_post=<key>."
  }

  assert {
    condition = alltrue([
      can(regex("resource \"semaphoreui_project_template\" \"status_post\" \\{\\s*for_each\\s*=\\s*local\\.status_posts", file("${path.module}/../../../templates-status-post.tf"))),
      can(regex("resource \"semaphoreui_project_schedule\" \"status_post\" \\{\\s*for_each\\s*=\\s*local\\.status_posts", file("${path.module}/../../../templates-status-post.tf"))),
    ])
    error_message = "The status_post template and schedule must both iterate local.status_posts."
  }

  assert {
    condition = can(regex(
      "view_id\\s*=\\s*semaphoreui_project_view[.]each\\[\"apps/deployed\"\\][.]id",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "status_post must use the deployed-ref view."
  }

  assert {
    condition = can(regex(
      "cron_format\\s*=\\s*each\\.value\\s*enabled\\s*=\\s*var\\.recurring_jobs_enabled",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "status_post schedules must be enabled by the recurring_jobs_enabled variable, not hardcoded."
  }

  assert {
    condition     = !can(regex("(?i)(token|secret|password|api[_-]?key|ghp_|github_pat_)", file("${path.module}/../../../templates-status-post.tf")))
    error_message = "status_post's declaration must be secret-free; its inputs reach the playbook through the run environment."
  }

  assert {
    condition = alltrue([
      for cron in regexall("tracker\\s*=\\s*format\\(\"([0-9]+) %d \\* \\* \\*\", local[.]status_post_daily_hour\\)", file("${path.module}/../../../templates-status-post.tf")) :
      tonumber(cron[0]) % 2 == 1 && tonumber(cron[0]) % 15 != 0
    ]) && length(regexall("tracker\\s*=\\s*format\\(\"([0-9]+) %d \\* \\* \\*\", local[.]status_post_daily_hour\\)", file("${path.module}/../../../templates-status-post.tf"))) == 1
    error_message = "The tracker status post must run once a day at local.status_post_daily_hour, on an odd minute, never on a quarter-hour mark."
  }

  assert {
    condition = can(regex(
      "gpu\\s*=\\s*\"7 \\* \\* \\* \\*\"",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "The gpu status post must run at minute 7 of every hour, pinned to the literal cron."
  }

  assert {
    condition = can(regex(
      "\"gpu-daily\"\\s*=\\s*format\\(\"41 %d \\* \\* \\*\", local[.]status_post_daily_hour\\)",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "The gpu-daily status post must run once daily at minute 41 of status_post_daily_hour."
  }

  assert {
    condition = can(regex(
      "\"pull-request\"\\s*=\\s*format\\(\"53 %d \\* \\* \\*\", local[.]status_post_daily_hour\\)",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "The pull-request status post must run once daily at minute 53 of status_post_daily_hour."
  }

  assert {
    condition = can(regex(
      "status_post_daily_hour\\s*=\\s*([0-9]|1[0-9]|2[0-3])\\n",
      file("${path.module}/../../../templates-status-post.tf")
    ))
    error_message = "status_post_daily_hour must be one literal UTC hour, 0 to 23."
  }
}
