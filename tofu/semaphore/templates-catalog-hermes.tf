# ansible-hermes templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_hermes = {
    hermes-agent = {
      repository       = "ansible-hermes"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "hermes_agent_group:!converge_manual_only_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Hermes agents converge from ansible-hermes."
    }
    hermes-hindsight = {
      repository       = "ansible-hermes"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "hindsight_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Hindsight converge from ansible-hermes."
    }
    hermes-proxy = {
      repository       = "ansible-hermes"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "squid_group"
      tags             = "squid"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Hermes egress proxy converge from ansible-hermes."
    }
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
