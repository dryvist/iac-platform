# ansible-smarthome templates. See templates-catalog.tf for field docs.

locals {
  smarthome_runner = concat(
    ["nix", "run"],
    flatten([for name, value in local.homelab_apps_runner_environment : ["--set-env-var", name, value] if name != "TOFU_INVENTORY_S3_URI"]),
    ["--unset-env-var", "RUN_ANSIBLE_PIN_FILE"],
    [local.homelab_contracts_run_ansible, "--"],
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
      description      = "Home Assistant converge from ansible-smarthome."
    }
  }
}
