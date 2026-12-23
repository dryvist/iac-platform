# ansible-hermes templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_hermes = {
    hermes-ui = {
      repository       = "ansible-hermes"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "hermes_ui_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Hermes web interface converge from ansible-hermes."
    }
  }
}
