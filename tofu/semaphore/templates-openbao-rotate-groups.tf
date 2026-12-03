# On-demand rotation of one secret group: the media domain's AppRole
# secret_id and every KV rotation row tagged group "media". Rows push to
# apps-media-rotate (templates-catalog-apps-rotate.tf) once per run.
# Auth: the scheduled AppRole pair from the platform env document the
# wrapper exports, as openbao-rotate-approles-scheduled uses. No schedule.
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
  suppress_success_alerts     = false
}
