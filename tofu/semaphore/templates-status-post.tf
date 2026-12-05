# Daily status posts rendered by playbooks/status-post.yml in the apps
# repository, one template and one schedule per post. A Semaphore schedule
# carries no task parameters, so the post is chosen by each template's own
# `-e status_post=<key>` argument; the map below is the one place a post is
# added. The metrics endpoint and chat channel reach the playbook through the
# apps environment, never this declaration.

locals {
  # The tracker post is a routine digest, nothing in it needs action within
  # the hour, so it runs once a day: a red line repeats at most every 24 h.
  # 12 UTC lands before the Eastern workday. The PR status post in
  # schedules.tf shares this hour. The gpu post instead runs hourly through
  # the Eastern daytime to track slot use.
  status_post_daily_hour = 12

  # Odd minutes, off the quarter-hour marks; the PR status post owns :53.
  status_posts = {
    tracker = format("37 %d * * *", local.status_post_daily_hour)
    # shortcut: fixed UTC hours follow EST; under EDT these run 10:07 to 22:07 Eastern, move to 13-23,0-1 if that matters.
    gpu = "7 0-2,14-23 * * *"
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

# Gated by recurring_jobs_enabled like pr_status_post: left false, applying
# this creates the schedules disabled.
resource "semaphoreui_project_schedule" "status_post" {
  for_each = local.status_posts

  project_id  = semaphoreui_project_template.status_post[each.key].project_id
  template_id = semaphoreui_project_template.status_post[each.key].id
  name        = "status-post-${each.key}"
  cron_format = each.value
  enabled     = var.recurring_jobs_enabled
}
