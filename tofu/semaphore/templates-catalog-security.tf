# Site templates of ansible-secrets-management. See templates-catalog.tf for field docs.

locals {
  ansible_templates_security = {
    security-authelia = {
      repository       = "ansible-secrets-management"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "authelia_group"
      tags             = "authelia"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Authelia converge from ansible-secrets-management, via --tags authelia."
    }
  }
}
