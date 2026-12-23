# Proxmox VE node templates. See templates-catalog.tf for field docs.

locals {
  proxmox_nodes_runner_environment = {
    RUN_ANSIBLE_IDENTITIES        = "semaphore?,ansible"
    RUN_ANSIBLE_FALLBACK_ON_ERROR = "1"
    RUN_ANSIBLE_CHECKOUT_GUARD    = "1"
    RUN_ANSIBLE_LIMIT_LOCALHOST   = "1"
    RUN_ANSIBLE_RECAP_CHECK       = "1"
    RUN_ANSIBLE_REQUIRE_RECAP     = "1"
    RUN_ANSIBLE_LOG_DIR           = ".ansible-run-logs"
    SSH_CERT_TTL                  = "2h"
  }
  proxmox_nodes_runner = concat(
    ["env"],
    [for name, value in local.proxmox_nodes_runner_environment : "${name}=${value}"],
    ["nix", "run", local.homelab_contracts_run_ansible, "--"],
  )

  # One node per template: a run ends after one hour, and a node with a long
  # self-test uses more than half of it. The number is the place of the node in
  # the inventory group, which is the upgrade order.
  ansible_templates_proxmox_nodes = {
    proxmox-nodes-upgrade-1 = {
      repository       = "proxmox-nodes"
      playbook         = "upgrade.yml"
      runner           = local.proxmox_nodes_runner
      limit            = "proxmox[0]"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 3600
      description      = "Weekly upgrade of the first Proxmox VE node. Restarts it only when needed."
    }
    proxmox-nodes-upgrade-2 = {
      repository       = "proxmox-nodes"
      playbook         = "upgrade.yml"
      runner           = local.proxmox_nodes_runner
      limit            = "proxmox[1]"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 3600
      description      = "Weekly upgrade of the second Proxmox VE node. Restarts it only when needed."
    }
    proxmox-nodes-upgrade-3 = {
      repository       = "proxmox-nodes"
      playbook         = "upgrade.yml"
      runner           = local.proxmox_nodes_runner
      limit            = "proxmox[2]"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 3600
      description      = "Weekly upgrade of the third Proxmox VE node. Restarts it only when needed."
    }
    proxmox-nodes-upgrade-4 = {
      repository       = "proxmox-nodes"
      playbook         = "upgrade.yml"
      runner           = local.proxmox_nodes_runner
      limit            = "proxmox[3]"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 3600
      description      = "Weekly upgrade of the fourth Proxmox VE node. Restarts it only when needed."
    }
    proxmox-nodes-check = {
      repository       = "proxmox-nodes"
      playbook         = "check.yml"
      runner           = local.proxmox_nodes_runner
      limit            = "proxmox"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 1800
      description      = "Checks every Proxmox VE node after the weekly upgrades and starts guests that ran before and are off."
    }
  }
}
