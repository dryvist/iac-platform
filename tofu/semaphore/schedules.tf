locals {
  # Semaphore (SEMAPHORE_VERSION in compose/.env.example) defaults its schedule
  # timezone to UTC. Neither compose/docker-compose.yml nor .env.example
  # overrides SEMAPHORE_SCHEDULE_TIMEZONE, so these cron values are UTC.
  scheduled_mutating_templates = [
    "splunk-weekly-update",
    "apps-agent-sandbox-credentials",
    "ai-laya-finetune-collect",
    "ai-llm-model-campaign-nightly",
    "proxmox-upgrade",
    "apps-upgrade",
    "apps-upgrade-lxc-1",
    "apps-upgrade-lxc-2",
    "apps-upgrade-lxc-3",
    "apps-upgrade-lxc-rest",
    "apps-upgrade-vms",
    "apps-leantime",
    "proxmox-oci-app-upgrade",
    "proxmox-ssh-ca-trust",
    "apps-github-runner",
    "ai-hermes-agent-wave-1",
    "ai-hermes-agent-wave-2",
    "ai-hermes-agent-wave-3",
    "ai-hermes-agent-wave-rest",
    "ai-llm-router",
  ]

  scheduled_templates = {
    for k, t in local.ansible_templates : k => t if try(t.schedule_enabled, false)
  }

  schedule_crons = {
    ai-llm-model-campaign-nightly  = "17 */6 * * *"
    apps-agent-sandbox-credentials = "13 4,16 * * *"
    apps-verify-grafana-dashboards = "17 6 * * *"
    apps-upgrade                   = "45 6 * * 6"
    apps-upgrade-lxc-1             = "46 6 * * 6"
    apps-upgrade-lxc-2             = "47 6 * * 6"
    apps-upgrade-lxc-3             = "48 6 * * 6"
    apps-upgrade-lxc-rest          = "49 6 * * 6"
    proxmox-upgrade                = "50 6 * * 6"
    apps-upgrade-vms               = "51 6 * * 6"
    splunk-validate                = "37 6 * * *"
    splunk-weekly-update           = "40 6 * * 6"
    apps-leantime                  = "55 6 * * 6"
    proxmox-oci-app-upgrade        = "5 7 * * 6"
    proxmox-ssh-ca-trust           = "23 5 * * *"
    # 30 min after openbao-rotate-approles-scheduled (13 3,15), which rotates the runner AppRole secret_id.
    apps-github-runner = "43 3,15 * * *"
    # Daily, outside the Saturday upgrade waves and the Sunday Hermes waves.
    ai-llm-router = "29 7 * * *"
    # Sunday, so the Hermes waves run alone: the Saturday upgrade jobs can
    # queue for hours behind three parallel task slots. 75 minutes apart, so a
    # wave that uses its whole rail ends before the next one starts.
    ai-hermes-agent-wave-1    = "13 9 * * 0"
    ai-hermes-agent-wave-2    = "28 10 * * 0"
    ai-hermes-agent-wave-3    = "43 11 * * 0"
    ai-hermes-agent-wave-rest = "58 12 * * 0"
  }
}

resource "terraform_data" "schedule_guard" {
  lifecycle {
    precondition {
      condition     = alltrue([for k, _ in local.schedule_crons : contains(keys(local.scheduled_templates), k)])
      error_message = "Every scheduled template must explicitly opt into scheduling."
    }
    precondition {
      condition     = alltrue([for k, _ in local.scheduled_templates : contains(keys(local.schedule_crons), k)])
      error_message = "Every template that explicitly opts into scheduling needs a cron."
    }
    precondition {
      condition = alltrue([
        for k, t in local.scheduled_templates : !t.mutating || contains(local.scheduled_mutating_templates, k)
      ])
      error_message = "Only ${join(", ", local.scheduled_mutating_templates)} may be both mutating and scheduled."
    }
    # Nothing unattended may run an unreleased ref. This asserts on the
    # `deployed` flag carried through from repositories.tf rather than on the
    # shape of the key, because a naming convention is not a control.
    precondition {
      condition = alltrue([
        for k, _ in local.schedule_crons :
        try(local.ansible_template_refs[k].deployed, false)
      ])
      error_message = "A cron is declared for a template that is not built from its repository's deployed branch. Scheduled runs are for the deployed ref only."
    }
  }
}

resource "semaphoreui_project_schedule" "scheduled" {
  for_each = local.schedule_crons

  project_id  = semaphoreui_project_template.ansible[each.key].project_id
  template_id = semaphoreui_project_template.ansible[each.key].id
  name        = each.key
  cron_format = each.value
  enabled     = true
}

moved {
  from = semaphoreui_project_schedule.non_mutating
  to   = semaphoreui_project_schedule.scheduled
}

# The Nautobot parity report, scheduled separately because it is not one of the
# wrapped Ansible templates. Safe to run unattended for a specific, checked
# reason: the script writes nothing and returns non-zero only on an API or IO
# error, so drift produces a report rather than a red run.
resource "semaphoreui_project_schedule" "nautobot_drift" {
  project_id  = semaphoreui_project_template.nautobot_drift.project_id
  template_id = semaphoreui_project_template.nautobot_drift.id
  name        = "nautobot-drift-report"
  cron_format = "47 6 * * *"
  enabled     = true
}

# Daily controller-only mirror sync, on the deployed apps ref.
resource "semaphoreui_project_schedule" "apps_sync_grafana_plugins" {
  project_id  = semaphoreui_project_template.apps_sync_grafana_plugins.project_id
  template_id = semaphoreui_project_template.apps_sync_grafana_plugins.id
  name        = "apps-sync-grafana-plugins"
  cron_format = "23 4 * * *"
  enabled     = true
}

# Every 12h, off the :00/:30 mark. Declared apart from
# schedule_crons/scheduled_templates, same as nautobot_drift's schedule above.
resource "semaphoreui_project_schedule" "openbao_rotate_scheduled" {
  project_id  = semaphoreui_project_template.openbao_rotate_scheduled.project_id
  template_id = semaphoreui_project_template.openbao_rotate_scheduled.id
  name        = "openbao-rotate-approles-scheduled"
  cron_format = "13 3,15 * * *"
  enabled     = true
}

# Every 5 minutes, off the :00/:15/:30/:45 marks: dispatch the pr-reconcile GitHub workflow.
resource "semaphoreui_project_schedule" "pr_reconcile_dispatch" {
  project_id  = semaphoreui_project_template.pr_reconcile_dispatch.project_id
  template_id = semaphoreui_project_template.pr_reconcile_dispatch.id
  name        = "pr-reconcile-dispatch"
  cron_format = "2-57/5 * * * *"
  enabled     = true
}

# Daily, at :53 of local.status_post_daily_hour (odd minute, off the
# quarter-hour marks; see templates-status-post.tf): run the PR census and
# post the chat status built from it. Declared apart from
# schedule_crons/scheduled, same as pr_reconcile_dispatch above, because the
# scheduled resource hardcodes enabled = true and this one is gated behind the
# recurring_jobs_enabled variable instead — left false, merging and applying
# this declaration creates the schedule disabled and changes nothing live.
resource "semaphoreui_project_schedule" "pr_status_post" {
  project_id  = semaphoreui_project_template.pr_status_post.project_id
  template_id = semaphoreui_project_template.pr_status_post.id
  name        = "pr-status-post"
  cron_format = format("53 %d * * *", local.status_post_daily_hour)
  enabled     = var.recurring_jobs_enabled
}
