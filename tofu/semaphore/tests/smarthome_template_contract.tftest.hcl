run "smarthome_repository_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "ansible-smarthome = \\{\\s*url\\s*=\\s*\"https://github[.]com/jpe-ansible/ansible-smarthome[.]git\"\\s*branch\\s*=\\s*\"main\"\\s*\\}",
      file("${path.module}/../../../variables.tf")
    ))
    error_message = "ansible-smarthome must use its public HTTPS origin and deployed main branch without preview branches."
  }
}

run "smarthome_project_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "ansible-smarthome\\s*=\\s*\"apps\"",
      file("${path.module}/../../../project.tf")
    ))
    error_message = "ansible-smarthome must use the existing apps Semaphore project."
  }
}

run "smarthome_template_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "smarthome-site\\s*=\\s*\\{[^}]*?repository\\s*=\\s*\"ansible-smarthome\"[^}]*?playbook\\s*=\\s*\"playbooks/site[.]yml\"[^}]*?limit\\s*=\\s*\"homeassistant_group\"[^}]*?mutating\\s*=\\s*true[^}]*?schedule_enabled\\s*=\\s*false[^}]*?extra_args\\s*=\\s*\\[\\s*\\][^}]*?description\\s*=\\s*\"Home Assistant converge from ansible-smarthome[.]\"",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
      )) && length(regexall(
      "smarthome-site\\s*=\\s*\\{[^}]*?tags\\s*=",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
    )) == 0
    error_message = "smarthome-site must be an unscheduled, mutating, full-playbook Home Assistant converge with no tags."
  }

  assert {
    condition = can(regex(
      "local[.]ansible_templates_smarthome,",
      file("${path.module}/../../../templates-catalog.tf")
    ))
    error_message = "The smarthome catalog must be merged into ansible_templates."
  }

  assert {
    condition = can(regex(
      "smarthome-site\\s*=\\s*\\{[^}]*?runner\\s*=\\s*local[.]smarthome_runner",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
    ))
    error_message = "smarthome-site must use the shared smarthome runner local."
  }

  assert {
    condition = can(regex(
      "smarthome_runner\\s*=\\s*concat\\(\\s*\\[\\s*\"nix\"\\s*,\\s*\"run\"\\s*\\]\\s*,\\s*flatten\\(\\s*\\[for name, value in local[.]homelab_apps_runner_environment\\s*:\\s*\\[\\s*\"--set-env-var\"\\s*,\\s*name\\s*,\\s*value\\s*\\]\\s*if name != \"TOFU_INVENTORY_S3_URI\"\\s*\\]\\s*\\)\\s*,\\s*\\[\\s*\"--unset-env-var\"\\s*,\\s*\"RUN_ANSIBLE_PIN_FILE\"\\s*\\]\\s*,\\s*\\[\\s*local[.]homelab_contracts_run_ansible\\s*,\\s*\"--\"\\s*\\]\\s*,?\\s*\\)",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
    ))
    error_message = "smarthome_runner must filter the inventory URI, unset only the pin file, and use the shared flake ref."
  }

  assert {
    condition = can(regex(
      "homelab_contracts_run_ansible\\s*=\\s*\"git[+]https://github[.]com/jpe-ansible/homelab-contracts[?]ref=refs/tags/v5&shallow=1#run-ansible\"",
      file("${path.module}/../../../templates-catalog-homelab-apps.tf")
      )) && can(regex(
      "homelab_apps_runner\\s*=\\s*concat(?s:.*local[.]homelab_contracts_run_ansible)",
      file("${path.module}/../../../templates-catalog-homelab-apps.tf")
      )) && length(regexall(
      "git[+]https://github[.]com/jpe-ansible/homelab-contracts[?]ref=refs/tags/v5&shallow=1#run-ansible",
      file("${path.module}/../../../templates-catalog-homelab-apps.tf")
    )) == 1
    error_message = "The homelab apps runner must reference one shared pinned homelab-contracts flake local."
  }

  assert {
    condition = length(regexall(
      "\"--unset-env-var\"",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
      )) == 1 && can(regex(
      "\"--unset-env-var\"\\s*,\\s*\"RUN_ANSIBLE_PIN_FILE\"",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
      )) && length(regexall(
      "TOFU_INVENTORY_S3_URI\"",
      file("${path.module}/../../../templates-catalog-smarthome.tf")
    )) == 1
    error_message = "The smarthome runner must filter the inventory URI and unset only RUN_ANSIBLE_PIN_FILE."
  }
}
