# ansible-smarthome templates. See templates-catalog.tf for field docs.

locals {
  smarthome_runner = concat(
    ["env"],
    ["-u", "RUN_ANSIBLE_PIN_FILE"],
    [for name, value in local.homelab_apps_runner_environment : "${name}=${value}" if name != "TOFU_INVENTORY_S3_URI" && value != null],
    ["nix", "run", local.homelab_contracts_run_ansible, "--"],
  )

  ansible_templates_smarthome = {
    smarthome-site = {
      repository       = "ansible-smarthome"
      playbook         = "playbooks/site.yml"
      runner           = local.smarthome_runner
      limit            = "homeassistant_group"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 600 # slowest good run 453 s
      description      = "Home Assistant converge from ansible-smarthome."
    }
  }
}
