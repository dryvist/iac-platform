# ansible-automation templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_automation = {
    automation-crawl4ai = {
      repository       = "ansible-automation"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "crawl4ai_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Crawl4AI converge from ansible-automation."
    }
    automation-dify = {
      repository       = "ansible-automation"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "dify_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Dify converge from ansible-automation."
    }
    automation-hatchet = {
      repository       = "ansible-automation"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "docker_ai_group"
      tags             = "hatchet_docker"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Hatchet converge from ansible-automation, via --tags hatchet_docker."
    }
    automation-langgraph = {
      repository       = "ansible-automation"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "langgraph_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "LangGraph converge from ansible-automation."
    }
    automation-n8n = {
      repository       = "ansible-automation"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "n8n_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "n8n converge from ansible-automation."
    }
  }
}
