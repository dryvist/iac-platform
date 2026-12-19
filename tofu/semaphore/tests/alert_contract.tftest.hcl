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
    condition = can(regex(
      "suppress_success_alerts\\s*=\\s*true",
      file("${path.module}/../../../templates.tf")
    ))
    error_message = "templates.tf must suppress success posts for every template."
  }

  assert {
    condition = alltrue([
      for f in fileset("${path.module}/../../../", "templates*.tf") :
      !can(regex("suppress_success_alerts\\s*=\\s*(false|each)", file("${path.module}/../../../${f}")))
    ])
    error_message = "No template file may post success: suppress_success_alerts is true everywhere."
  }
}
