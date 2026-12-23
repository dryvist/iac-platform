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
  }
}
