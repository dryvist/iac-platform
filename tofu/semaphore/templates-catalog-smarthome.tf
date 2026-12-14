# ansible-smarthome templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_smarthome = {
    smarthome-site = {
      repository       = "ansible-smarthome"
      playbook         = "playbooks/site.yml"
      limit            = "homeassistant_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Home Assistant converge from ansible-smarthome."
    }
  }
}
