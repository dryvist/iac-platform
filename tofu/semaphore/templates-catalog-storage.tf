# ansible-storage templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_storage = {
    storage-object-storage = {
      repository       = "ansible-storage"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "object_storage_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Object storage converge from ansible-storage."
    }
    storage-proxmox-backup-server = {
      repository       = "ansible-storage"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "pbs_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1020 # slowest good run 777 s
      description      = "Proxmox Backup Server converge from ansible-storage."
    }
  }
}
