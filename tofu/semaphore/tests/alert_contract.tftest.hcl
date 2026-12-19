# Contract: every project posts failed tasks to ntfy through Semaphore's built-in notifier, and no template posts success.
# Read as raw text for the reason given in fixtures/noop/main.tf.

run "alert_notifier_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "SEMAPHORE_SLACK_URL:[[:space:]]*\\S+\\?template=semaphore",
      file("${path.module}/../../../../../compose/docker-compose.yml")
      )) && can(regex(
      "SEMAPHORE_SLACK_ALERT:[[:space:]]*\"true\"",
      file("${path.module}/../../../../../compose/docker-compose.yml")
    ))
    error_message = "compose/docker-compose.yml must enable the notifier and select the semaphore message template."
  }

  assert {
    condition = can(regex(
      "alert\\s*=\\s*true",
      file("${path.module}/../../../project.tf")
    ))
    error_message = "project.tf must turn alerts on for every project."
  }

  assert {
    condition = alltrue([
      for f in fileset("${path.module}/../../../", "templates*.tf") :
      length(regexall("resource\\s+\"semaphoreui_project_template\"", file("${path.module}/../../../${f}")))
      == length(regexall("suppress_success_alerts\\s*=\\s*true\\s*\\n", file("${path.module}/../../../${f}")))
    ])
    error_message = "Every semaphoreui_project_template resource must set suppress_success_alerts = true literally: no template posts success."
  }
}
