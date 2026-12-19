# Status posts rendered by playbooks/status-post.yml in the apps repository,
# one template and one schedule per post. A Semaphore schedule carries no task
# parameters, so each template chooses its post with `-e status_post=<key>`;
# the map below is the one place a post is added. The metrics endpoint and chat
# channel reach the playbook through the apps environment, never this
# declaration.

locals {
  # The tracker post is a routine digest, nothing in it needs action within
  # the hour, so it runs once a day: a red line repeats at most every 24 h.
  # 12 UTC lands before the Eastern workday. The tracker, daily GPU summary,
  # and pull-request census share this hour; the GPU post runs hourly around
  # the clock to track slot use.
  status_post_daily_hour = 12

  # One map defines the hourly GPU post at :07 and the daily tracker digest at
  # :37, GPU summary at :41, and pull-request census at :53.
  status_posts = {
    tracker        = format("37 %d * * *", local.status_post_daily_hour)
    gpu            = "7 * * * *"
    "gpu-daily"    = format("41 %d * * *", local.status_post_daily_hour)
    "pull-request" = format("53 %d * * *", local.status_post_daily_hour)
  }
}

resource "semaphoreui_project_template" "status_post" {
  for_each = local.status_posts

  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_inventory.homelab_tofu["apps"].file.repository_id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["apps"].id
  environment_id = semaphoreui_project_environment.homelab["apps"].id

  # Deployed ref only: this one is scheduled, and nothing scheduled runs an
  # unreleased ref.
  view_id = semaphoreui_project_view.each["apps/deployed"].id

  name        = "status-post-${each.key}"
  description = "Renders and posts the ${each.key} status from the metrics store; the endpoint and channel come from the environment."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/status-post.yml",
    "-i", "localhost,",
    "--limit", "localhost",
    "-e", "status_post=${each.key}",
  ]

  # Success alerts would fire every run; failures still alert.
  allow_override_args_in_task = false
  suppress_success_alerts     = true
}

moved {
  from = semaphoreui_project_template.pr_status_post
  to   = semaphoreui_project_template.status_post["pull-request"]
}

# All four status-post schedules are gated by recurring_jobs_enabled; with
# its default false, applying this configuration creates them disabled.
resource "semaphoreui_project_schedule" "status_post" {
  for_each = local.status_posts

  project_id  = semaphoreui_project_template.status_post[each.key].project_id
  template_id = semaphoreui_project_template.status_post[each.key].id
  name        = "status-post-${each.key}"
  cron_format = each.value
  enabled     = var.recurring_jobs_enabled
}

moved {
  from = semaphoreui_project_schedule.pr_status_post
  to   = semaphoreui_project_schedule.status_post["pull-request"]
}
