# ansible-cicd templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_cicd = {
    cicd-github-runner = {
      repository       = "ansible-cicd"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "docker_vms"
      tags             = "github_runner"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "GitHub runner converge from ansible-cicd, via --tags github_runner."
    }
    cicd-github-runner-arc = {
      repository       = "ansible-cicd"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "github_runner_arc"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "GitHub runner scale set converge from ansible-cicd."
    }
  }
}
