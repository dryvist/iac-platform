run "monthly_upgrade_schedule_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "apps-upgrade = \\{[\\s\\S]*?repository\\s*=\\s*\"ansible-proxmox-apps\"[\\s\\S]*?playbook\\s*=\\s*\"playbooks/upgrade\\.yml\"[\\s\\S]*?limit\\s*=\\s*\"lxc_containers\"[\\s\\S]*?mutating\\s*=\\s*true[\\s\\S]*?schedule_enabled\\s*=\\s*true[\\s\\S]*?extra_args\\s*=\\s*\\[\\s*\\]",
      file("${path.module}/../../../templates-catalog-apps.tf")
    ))
    error_message = "apps-upgrade must use the guest upgrade playbook for every LXC container and be scheduled."
  }

  assert {
    condition = can(regex(
      "apps-upgrade-lxc-rest = \\{[^{}]*?\\blimit\\s*=\\s*\"lxc_containers,!upgrade_wave_0,!upgrade_wave_1,!upgrade_wave_2,!upgrade_wave_3\"",
      file("${path.module}/../../../templates-catalog-apps-upgrade.tf")
    ))
    error_message = "apps-upgrade-lxc-rest must be the exact comma-form complement of waves 0 to 3 within lxc_containers."
  }

  assert {
    condition = alltrue([
      can(regex("apps-upgrade-lxc-1\\s*=\\s*\"46 6 \\* \\* 6\"", file("${path.module}/../../../schedules.tf"))),
      can(regex("apps-upgrade-lxc-2\\s*=\\s*\"47 6 \\* \\* 6\"", file("${path.module}/../../../schedules.tf"))),
      can(regex("apps-upgrade-lxc-3\\s*=\\s*\"48 6 \\* \\* 6\"", file("${path.module}/../../../schedules.tf"))),
      can(regex("apps-upgrade-lxc-rest\\s*=\\s*\"49 6 \\* \\* 6\"", file("${path.module}/../../../schedules.tf"))),
      can(regex("apps-upgrade-vms\\s*=\\s*\"51 6 \\* \\* 6\"", file("${path.module}/../../../schedules.tf"))),
    ])
    error_message = "The four LXC wave crons and the VM upgrade cron must be scheduled Saturday at 06:46, 06:47, 06:48, 06:49 and 06:51 UTC."
  }

  assert {
    condition = alltrue([
      for part in ["lxc-1", "lxc-2", "lxc-3", "lxc-rest", "vms"] :
      can(regex("paused_schedules = \\[[^\\]]*\"apps-upgrade-${part}\"", file("${path.module}/../../../schedules.tf")))
    ])
    error_message = "Only apps-upgrade may start the weekly guest upgrade; the schedules of its parts stay paused."
  }

  assert {
    condition = can(regex(
      "apps-upgrade\\s*=\\s*\"45 6 \\* \\* 6\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The Debian guest upgrade must be scheduled Saturday at 06:45 UTC."
  }

  assert {
    condition = alltrue([
      for idx in [0, 1, 2, 3] :
      can(regex(
        "proxmox-nodes-upgrade-${idx + 1} = \\{[^{}]*?playbook\\s*=\\s*\"upgrade\\.yml\"[^{}]*?limit\\s*=\\s*\"proxmox\\[${idx}\\]\"",
        file("${path.module}/../../../templates-catalog-proxmox-nodes.tf")
      )) &&
      can(regex(
        "paused_schedules = \\[[^\\]]*\"proxmox-nodes-upgrade-${idx + 1}\"",
        file("${path.module}/../../../schedules.tf")
      ))
    ])
    error_message = "Each proxmox-nodes-upgrade-N template must target proxmox[N-1] with upgrade.yml and stay in paused_schedules."
  }

  assert {
    condition = can(regex(
      "proxmox-nodes-check\\s*=\\s*\"[^\"]+\"",
      file("${path.module}/../../../schedules.tf")
      )) && !can(regex(
      "paused_schedules = \\[[^\\]]*\"proxmox-nodes-check\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "proxmox-nodes-check must have a cron in schedule_crons and must not be in paused_schedules."
  }

  assert {
    condition = can(regex(
      "splunk-weekly-update\\s*=\\s*\"40 6 \\* \\* 6\"",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The weekly Splunk update must be scheduled Saturday at 06:40 UTC."
  }

  assert {
    condition = can(regex(
      "contains\\(local\\.scheduled_mutating_templates, k\\)",
      file("${path.module}/../../../schedules.tf")
      )) && can(regex(
      "join\\(.*local\\.scheduled_mutating_templates",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "The mutating schedule guard must explicitly allow both monthly upgrade templates by name."
  }
}
