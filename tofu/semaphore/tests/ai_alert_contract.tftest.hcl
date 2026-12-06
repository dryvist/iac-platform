# Contract: only the ai project posts failed tasks to ntfy through Semaphore's built-in notifier.
# Read as raw text for the reason given in fixtures/noop/main.tf.

run "ai_alert_notifier_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "SEMAPHORE_SLACK_URL:[[:space:]]*\\S+template=yes&priority=high&",
      file("${path.module}/../../../../../compose/docker-compose.yml")
      )) && can(regex(
      "SEMAPHORE_SLACK_ALERT:[[:space:]]*\"true\"",
      file("${path.module}/../../../../../compose/docker-compose.yml")
    ))
    error_message = "compose/docker-compose.yml must enable the notifier and send a templated, high-priority message."
  }

  assert {
    condition = can(regex(
      "alert\\s*=\\s*each\\.value\\s*==\\s*\"ai\"",
      file("${path.module}/../../../project.tf")
    ))
    error_message = "project.tf must turn alerts on for the ai project only."
  }

  assert {
    condition = can(regex(
      "suppress_success_alerts\\s*=\\s*each\\.value\\.project\\s*==\\s*\"ai\"",
      file("${path.module}/../../../templates.tf")
    ))
    error_message = "templates.tf must suppress success posts for ai templates."
  }
}
