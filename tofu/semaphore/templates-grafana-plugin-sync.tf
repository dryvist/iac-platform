# Grafana plugin mirror: refreshes the plugins available to the Grafana role.
#
# Declared apart from ansible_templates because the playbook runs on localhost
# only. The catalog appends `,localhost` to a host group and the wrapper fails a
# run whose recap shows only localhost under such a limit; `--limit localhost` is
# the shape for a controller-only playbook (see templates-cribl-packs.tf).
#
# Deployed ref only: the daily schedule must never run an unreleased ref.
resource "semaphoreui_project_template" "apps_sync_grafana_plugins" {
  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_repository.ansible["apps/ansible-proxmox-apps"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["apps"].id
  environment_id = semaphoreui_project_environment.homelab["apps"].id
  view_id        = semaphoreui_project_view.each["apps/deployed"].id

  name        = "apps-sync-grafana-plugins"
  description = "Mirror Grafana plugins into object storage for the Grafana role."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/sync-grafana-plugins.yml",
    "--limit", "localhost", "--diff",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = false
}
