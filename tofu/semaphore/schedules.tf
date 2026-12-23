locals {
  # Semaphore (SEMAPHORE_VERSION in compose/.env.example) defaults its schedule
  # timezone to UTC. Neither compose/docker-compose.yml nor .env.example
  # overrides SEMAPHORE_SCHEDULE_TIMEZONE, so these cron values are UTC.
  scheduled_mutating_templates = [
    "splunk-weekly-update",
    "apps-agent-sandbox-credentials",
    "ai-laya-finetune-collect",
    "agent-evals-nightly",
    "agent-evals-weekly",
    "ai-llm-model-campaign-nightly",
    "proxmox-nodes-upgrade-1",
    "proxmox-nodes-upgrade-2",
    "proxmox-nodes-upgrade-3",
    "proxmox-nodes-upgrade-4",
    "proxmox-nodes-check",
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
    "apps-hatchet",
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
    # Not on Sunday: 02:41 to 06:00 belongs to the node upgrades.
    agent-evals-nightly                     = "19 4 * * 1-6"
    agent-evals-weekly                      = "23 5 * * 6"
    ai-llm-model-campaign-nightly           = "17 */6 * * *"
    apps-agent-sandbox-credentials          = "13 4,16 * * *"
    observability-verify-grafana-dashboards = "17 6 * * *"
    apps-upgrade                            = "45 6 * * 6"
    apps-upgrade-lxc-1                      = "46 6 * * 6"
    apps-upgrade-lxc-2                      = "47 6 * * 6"
    apps-upgrade-lxc-3                      = "48 6 * * 6"
    apps-upgrade-lxc-rest                   = "49 6 * * 6"
    apps-upgrade-vms                        = "51 6 * * 6"
    splunk-validate                         = "37 6 * * *"
    splunk-weekly-update                    = "40 6 * * 6"
    apps-leantime                           = "55 6 * * 6"
    proxmox-oci-app-upgrade                 = "5 7 * * 6"
    # Tuesday to Saturday: Sunday has the node upgrades, and nothing converges in the night from Sunday to Monday.
    proxmox-ssh-ca-trust = "23 5 * * 2-6"
    # 30 min after openbao-rotate-approles-scheduled (13 3,15), which rotates the runner AppRole secret_id.
    apps-github-runner = "43 3,15 * * *"
    # Weekly, in the 06:00-07:00 maintenance slot: the worker hosts hold an AppRole secret_id that lives 30 days.
    apps-hatchet = "41 6 * * 0"
    # Tuesday to Saturday: Sunday has the Hermes waves, and nothing converges in the night from Sunday to Monday.
    ai-llm-router = "29 7 * * 2-6"
    # Sunday, so the Hermes waves run alone: the Saturday upgrade jobs can
    # queue for hours behind three parallel task slots. 75 minutes apart, so a
    # wave that uses its whole rail ends before the next one starts. All waves
    # end before 12:15 UTC.
    ai-hermes-agent-wave-1    = "13 7 * * 0"
    ai-hermes-agent-wave-2    = "28 8 * * 0"
    ai-hermes-agent-wave-3    = "43 9 * * 0"
    ai-hermes-agent-wave-rest = "58 10 * * 0"
    # Saturday evening US Eastern, 45 minutes apart. The project runs one task
    # at a time, so a longer run only delays the next node.
    proxmox-nodes-upgrade-1 = "41 2 * * 0"
    proxmox-nodes-upgrade-2 = "26 3 * * 0"
    proxmox-nodes-upgrade-3 = "11 4 * * 0"
    proxmox-nodes-upgrade-4 = "56 4 * * 0"
    # After the restart of the last node, which hosts the runner.
    proxmox-nodes-check = "37 6 * * 0"
  }

  # These keep their cron and do not run.
  paused_schedules = [
    "ai-llm-model-campaign-nightly", # Task 11211: its inputs are outdated.
    # apps-upgrade covers every container in one run, two guests first and alone.
    "apps-upgrade-lxc-1",
    "apps-upgrade-lxc-2",
    "apps-upgrade-lxc-3",
    "apps-upgrade-lxc-rest",
    "apps-upgrade-vms",
    # Started by hand.
    "proxmox-nodes-upgrade-1",
    "proxmox-nodes-upgrade-2",
    "proxmox-nodes-upgrade-3",
    "proxmox-nodes-upgrade-4",
  ]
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
  enabled     = !contains(local.paused_schedules, each.key)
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

# Every 15 minutes, off the :00/:15/:30/:45 marks: dispatch the pr-reconcile GitHub workflow.
resource "semaphoreui_project_schedule" "pr_reconcile_dispatch" {
  project_id  = semaphoreui_project_template.pr_reconcile_dispatch.project_id
  template_id = semaphoreui_project_template.pr_reconcile_dispatch.id
  name        = "pr-reconcile-dispatch"
  cron_format = "7-52/15 * * * *"
  enabled     = true
}

