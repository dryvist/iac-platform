# ansible-productivity templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_productivity = {
    productivity-nautobot = {
      repository       = "ansible-productivity"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "nautobot_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Nautobot converge from ansible-productivity."
    }
    productivity-vikunja = {
      repository       = "ansible-productivity"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "vikunja_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Vikunja converge from ansible-productivity."
    }
    productivity-youtrack = {
      repository       = "ansible-productivity"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "localhost"
      tags             = "youtrack"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "YouTrack converge from ansible-productivity, via --tags youtrack."
    }
    productivity-zammad = {
      repository       = "ansible-productivity"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "zammad_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Zammad converge from ansible-productivity."
    }
  }
}
