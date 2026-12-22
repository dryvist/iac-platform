# Recovery of the always-on workstation, kept in its own file because
# templates-catalog-apps.tf is at the 12 KB File Size gate. See
# templates-catalog.tf for field docs.
locals {
  ansible_templates_apps_workstation_recovery = {
    # The playbook changes nothing on a healthy workstation. A task cannot add
    # arguments, so the host stays the one the playbook selects.
    workstation-recovery = {
      repository                  = "ansible-proxmox-apps"
      playbook                    = "playbooks/workstation-recovery.yml"
      limit                       = "workstation_recovery"
      mutating                    = true
      schedule_enabled            = false
      deployed_only               = true
      allow_override_args_in_task = false
      extra_args                  = []
      description                 = "Recovers the always-on workstation when it starts no new programs."
    }
  }
}
