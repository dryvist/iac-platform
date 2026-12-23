# One project per Ansible run lane: `pve` (ansible-proxmox and proxmox-nodes), `apps`
# (ansible-proxmox-apps, ansible-smarthome, the site templates of
# ansible-secrets-management and every group repository that shares its hosts),
# `secrets` (the OpenBao-tagged apps templates plus standalone
# ansible-secrets-management rotate/seed templates, kept apart so they only queue
# behind each other), `observability` (ansible-splunk) and `ai` (ansible-proxmox-ai,
# ansible-automation, ansible-hermes and ansible-llm). A catalog entry lands in its
# repository's project unless it names `project` itself (templates-catalog.tf).
#
# Two concurrency limits, deliberately different:
#
#   * per project, local.project_max_parallel_tasks — `apps` runs three tasks at
#     once and `ai` two, because a group template has its own guests; the other
#     projects run one. Semaphore never runs one template twice at once, but a
#     template and its `@ develop` variant are two. A template for all guests
#     (baseline, site) runs alone: its owner announces the run first;
#   * server-wide, var.max_parallel_tasks — the shared memory budget of the
#     runner (compose/docker-compose.yml &max_parallel_tasks, held equal by
#     tests/max_parallel_tasks_contract.tftest.hcl). Overlap of two templates on
#     one host is accepted: apt/dpkg locks are waited on, not raced.
#
# Declarative-drift audit (semaphoreui_project): the provider exposes exactly
# five settable attributes — name, alert, alert_chat, max_parallel_tasks, and
# (implicitly) nothing else; `id` and `created` are computed. All four settable
# ones are declared below, so none of them can drift silently.
locals {
  semaphore_project_names = toset(["pve", "apps", "secrets", "observability", "ai"])

  # Where a catalog entry lands when it does not name `project` itself.
  repository_projects = {
    ansible-proxmox            = "pve"
    proxmox-nodes              = "pve"
    ansible-proxmox-apps       = "apps"
    ansible-smarthome          = "apps"
    ansible-business           = "apps"
    ansible-networking         = "apps"
    ansible-observability      = "apps"
    ansible-database           = "apps"
    ansible-storage            = "apps"
    ansible-productivity       = "apps"
    ansible-cicd               = "apps"
    ansible-agents             = "apps"
    ansible-secrets-management = "apps"
    ansible-splunk             = "observability"
    ansible-proxmox-ai         = "ai"
    ansible-automation         = "ai"
    ansible-hermes             = "ai"
    ansible-llm                = "ai"
  }

  project_max_parallel_tasks = merge({ for p in local.semaphore_project_names : p => 1 }, { ai = 2, apps = 3 })
}

resource "semaphoreui_project" "each" {
  for_each = local.semaphore_project_names

  name = "${var.project_name}-${each.value}"

  # Semaphore's notifier is one server-wide Slack-format webhook (the
  # SEMAPHORE_SLACK_ALERT / SEMAPHORE_SLACK_URL pair on the semaphore service
  # in compose/docker-compose.yml, posting to the ntfy observability topic). A
  # project's posts are gated by this flag, and every project sets it: a
  # failed run must page immediately rather than wait for the next log
  # review. Success posts are dropped separately, per template (templates.tf).
  # Every project's outcomes still reach Splunk through the Ansible
  # converge-telemetry callback and the container log pipeline; the notifier
  # adds the push channel, it does not replace the log channel. alert_chat is
  # Telegram-specific and unused.
  alert      = true
  alert_chat = ""

  max_parallel_tasks = local.project_max_parallel_tasks[each.value]

  lifecycle {
    precondition {
      condition     = local.project_max_parallel_tasks[each.value] <= var.max_parallel_tasks
      error_message = "A project's own cap cannot exceed the server-wide max_parallel_tasks budget."
    }
  }
}

# The original single project becomes `apps`, so it keeps its id and the apps
# templates move in place instead of being recreated.
moved {
  from = semaphoreui_project.homelab
  to   = semaphoreui_project.each["apps"]
}

# Repositories and inventories both REQUIRE an ssh_key_id even when no
# credential is needed. Repositories are cloned over HTTPS, and a private one
# is read with the git credential helper of the image, and hosts are reached
# with an ephemeral OpenBao-signed certificate minted per run by
# run-ansible.sh — not with a key stored in Semaphore. So the correct key is the
# special None key rather than a real secret this repo would then have to hold.
#
# Declarative-drift audit (semaphoreui_project_key): the settable attributes are
# name, project_id, and exactly one of none / ssh / login_password. `none` is
# chosen and the other two are deliberately absent — setting any of them would
# mean a credential lives in Semaphore, which is what the certificate path
# exists to avoid.
resource "semaphoreui_project_key" "none" {
  for_each = local.semaphore_project_names

  project_id = semaphoreui_project.each[each.value].id
  name       = "none"
  none       = {}
}

moved {
  from = semaphoreui_project_key.none
  to   = semaphoreui_project_key.none["apps"]
}
