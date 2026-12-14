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
}
