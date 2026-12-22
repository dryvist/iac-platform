# On-demand rotation of selected secret groups: openbao_rotate_media rotates
# the media domain's AppRole secret_id and every KV rotation row tagged group
# "media", with rows pushing to apps-media-rotate
# (templates-catalog-apps-rotate.tf) once per run;
# openbao_rotate_agent_workstation rotates the agent-workstation domain's
# AppRole secret_id only. Auth: the scheduled AppRole pair from the platform
# env document the wrapper exports, as openbao-rotate-approles-scheduled uses.
# No schedule on either template.
resource "semaphoreui_project_template" "openbao_rotate_media" {
  project_id     = semaphoreui_project.each["secrets"].id
  repository_id  = semaphoreui_project_repository.ansible["secrets/ansible-secrets-management@develop"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["secrets"].id
  environment_id = semaphoreui_project_environment.homelab["secrets"].id
  view_id        = semaphoreui_project_view.each["secrets/develop"].id

  name        = "openbao-rotate-media @ develop"
  description = "Rotates the media secret group: the media AppRole secret_id and every KV row in group media, then one media converge. Runs the develop ref, on demand only."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/openbao-rotate-approles.yml",
    "-i", "localhost,",
    "--limit", "localhost", "--diff",
    "-e", "openbao_rotate_domains=media",
    "-e", "rotate_kv_groups=media",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = true
}

resource "semaphoreui_project_template" "openbao_rotate_agent_workstation" {
  project_id     = semaphoreui_project.each["secrets"].id
  repository_id  = semaphoreui_project_repository.ansible["secrets/ansible-secrets-management@develop"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["secrets"].id
  environment_id = semaphoreui_project_environment.homelab["secrets"].id
  view_id        = semaphoreui_project_view.each["secrets/develop"].id

  name        = "openbao-rotate-agent-workstation @ develop"
  description = "Rotates the agent-workstation AppRole secret_id only. Runs the develop ref, on demand only."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/openbao-rotate-approles.yml",
    "-i", "localhost,",
    "--limit", "localhost", "--diff",
    "-e", "openbao_rotate_domains=agent-workstation",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = true
}
