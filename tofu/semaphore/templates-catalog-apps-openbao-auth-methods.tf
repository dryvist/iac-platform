# The OpenBao auth-methods phase template, kept in its own file because
# templates-catalog-apps.tf is at the 12 KB File Size gate. See
# templates-catalog.tf for field docs.
locals {
  ansible_templates_apps_openbao_auth_methods = {
    apps-openbao-auth-methods = {
      repository       = "ansible-proxmox-apps"
      project          = "secrets"
      playbook         = "playbooks/site.yml"
      limit            = "openbao_group"
      tags             = "openbao_auth_methods"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 2700
      extra_args       = []
      description      = "OpenBao auth-method phase only (AppRole/JWT auth methods and Terrakube workspace JWT roles), via --tags openbao_auth_methods."
    }
  }
}
