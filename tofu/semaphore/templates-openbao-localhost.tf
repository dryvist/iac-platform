# The localhost OpenBao templates, declared apart from templates.tf to keep
# that file under the size limit, same as templates-nautobot.tf and
# templates-openbao-rotate-groups.tf. Their plays run on localhost only: no
# host pattern, the play names localhost itself, so they pass `-i localhost,`
# the way templates-openbao-rotate-groups.tf does.

# Every 12h: rotate openbao_secrets domain AppRole secret_ids. Declared
# apart from ansible_templates: no host pattern, the play names localhost
# itself.
# Auth: the scheduled AppRole pair from the platform env document the
# wrapper exports.
resource "semaphoreui_project_template" "openbao_rotate_scheduled" {
  project_id     = semaphoreui_project.each["secrets"].id
  repository_id  = semaphoreui_project_repository.ansible["secrets/ansible-secrets-management"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["secrets"].id
  environment_id = semaphoreui_project_environment.homelab["secrets"].id

  # Deployed ref only: this one is scheduled, and nothing scheduled runs an
  # unreleased ref.
  view_id = semaphoreui_project_view.each["secrets/deployed"].id

  name        = "openbao-rotate-approles-scheduled"
  description = "Scheduled rotation of openbao_secrets domain AppRole secret_ids."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/openbao-rotate-approles.yml",
    "-i", "localhost,",
    "--limit", "localhost", "--diff",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = false
}

# One-shot seed of host secret-zero identities into the env document.
# Manual only: no schedule reaches it. Same auth as the scheduled rotation.
resource "semaphoreui_project_template" "openbao_seed_host_secret_zero" {
  project_id     = semaphoreui_project.each["secrets"].id
  repository_id  = semaphoreui_project_repository.ansible["secrets/ansible-secrets-management@develop"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["secrets"].id
  environment_id = semaphoreui_project_environment.homelab["secrets"].id
  view_id        = semaphoreui_project_view.each["secrets/develop"].id

  name        = "openbao-seed-host-secret-zero @ develop"
  description = "Seeds host secret-zero AppRole pairs into the env document; skips any already present. Runs the develop ref, on demand only."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/openbao-seed-host-secret-zero.yml",
    "-i", "localhost,",
    "--limit", "localhost", "--diff",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = false
}
