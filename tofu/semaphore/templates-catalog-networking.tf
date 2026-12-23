# ansible-networking templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_networking = {
    networking-haproxy = {
      repository       = "ansible-networking"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "haproxy_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "HAProxy converge from ansible-networking."
    }
  }
}
