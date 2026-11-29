# Tags-only templates: one per repository whose entry playbook refuses a launch
# that names no tags. Each pins `--tags tags_required`, a tag no role task
# carries. A launch's own `--tags` are appended after it and Ansible merges them,
# so only the chunk the launch names runs. With none named, the playbook's first
# play (tagged tags_required) fails before anything converges.
# See templates-catalog.tf for field docs.

locals {
  ansible_templates_tags = {
    ai-tags = {
      repository  = "ansible-proxmox-ai"
      playbook    = "playbooks/site.yml"
      limit       = "all"
      tags        = "tags_required"
      mutating    = true
      description = "Converge only the tags named at launch (--tags <tag>[,<tag>...]). Refuses to run when none are named."
    }

    apps-tags = {
      repository  = "ansible-proxmox-apps"
      playbook    = "playbooks/site.yml"
      limit       = "all"
      tags        = "tags_required"
      mutating    = true
      description = "Converge only the tags named at launch (--tags <tag>[,<tag>...]). Refuses to run when none are named."
    }
  }
}
