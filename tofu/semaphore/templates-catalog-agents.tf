# ansible-agents templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_agents = {
    agents-agent-guest = {
      repository       = "ansible-agents"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "ai_agent_pool_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Agent guests converge from ansible-agents."
    }
    agents-agent-sandbox = {
      repository       = "ansible-agents"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "agent_sandbox_host"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Agent sandbox converge from ansible-agents."
    }
    agents-openhands = {
      repository       = "ansible-agents"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "openhands_host"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "OpenHands converge from ansible-agents."
    }
  }
}
