run "proxmox_guest_snapshot_template_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "proxmox-guest-snapshot\\s*=\\s*\\{[\\s\\S]*?repository\\s*=\\s*\"ansible-proxmox\"[\\s\\S]*?playbook\\s*=\\s*\"playbooks/guest-snapshot\\.yml\"[\\s\\S]*?limit\\s*=\\s*\"localhost\"[\\s\\S]*?mutating\\s*=\\s*true[\\s\\S]*?schedule_enabled\\s*=\\s*false[\\s\\S]*?extra_args\\s*=\\s*\\[\\s*\\]",
      file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
    ))
    error_message = "The guest-snapshot template must use the snapshot playbook and remain unscheduled and mutating."
  }

  assert {
    condition = alltrue([
      for v in ["pve_guest_snapshot_vmid", "pve_guest_snapshot_name"] :
      can(regex(
        "name\\s*=\\s*\"${v}\"\\s+title\\s*=\\s*\"[^\"]*\"\\s+description\\s*=\\s*\"[^\"]*\"\\s+required\\s*=\\s*true",
        regex(
          "proxmox-guest-snapshot\\s*=\\s*\\{([\\s\\S]*?)\\n    \\}",
          file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
        )[0]
      ))
    ])
    error_message = "The guest-snapshot template must require the guest VMID and snapshot name survey values."
  }

  assert {
    condition = alltrue([
      for v in ["pve_guest_snapshot_description", "pve_guest_snapshot_state", "pve_guest_snapshot_vmstate"] :
      can(regex(
        "name\\s*=\\s*\"${v}\"\\s+title\\s*=\\s*\"[^\"]*\"\\s+description\\s*=\\s*\"[^\"]*\"\\s+required\\s*=\\s*false",
        regex(
          "proxmox-guest-snapshot\\s*=\\s*\\{([\\s\\S]*?)\\n    \\}",
          file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
        )[0]
      ))
    ])
    error_message = "The guest-snapshot template must keep the description, state and vmstate survey values optional."
  }

  assert {
    condition = can(regex(
      "name\\s*=\\s*\"pve_guest_snapshot_state\"[\\s\\S]*?description\\s*=\\s*\"[^\"]*defaults to present\\.\"",
      regex(
        "proxmox-guest-snapshot\\s*=\\s*\\{([\\s\\S]*?)\\n    \\}",
        file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
      )[0]
      )) && can(regex(
      "name\\s*=\\s*\"pve_guest_snapshot_vmstate\"[\\s\\S]*?description\\s*=\\s*\"[^\"]*defaults to false\\.\"",
      regex(
        "proxmox-guest-snapshot\\s*=\\s*\\{([\\s\\S]*?)\\n    \\}",
        file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
      )[0]
    ))
    error_message = "The state and vmstate survey values must name their defaults, which the survey type itself cannot carry."
  }

  assert {
    condition = can(regex(
      "name\\s*=\\s*\"pve_guest_snapshot_state\"[\\s\\S]*?enum_values\\s*=\\s*\\{\\s*present\\s*=\\s*\"present\"\\s*absent\\s*=\\s*\"absent\"\\s*\\}",
      regex(
        "proxmox-guest-snapshot\\s*=\\s*\\{([\\s\\S]*?)\\n    \\}",
        file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
      )[0]
      )) && can(regex(
      "name\\s*=\\s*\"pve_guest_snapshot_vmstate\"[\\s\\S]*?enum_values\\s*=\\s*\\{\\s*false\\s*=\\s*\"false\"\\s*true\\s*=\\s*\"true\"\\s*\\}",
      regex(
        "proxmox-guest-snapshot\\s*=\\s*\\{([\\s\\S]*?)\\n    \\}",
        file("${path.module}/../../../templates-catalog-proxmox-guests.tf")
      )[0]
    ))
    error_message = "The snapshot state and memory survey values must offer exactly their two documented choices."
  }
}
