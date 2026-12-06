# Contract: failed tasks of the ai project page through Semaphore's built-in
# notifier to the ntfy observability topic, and nothing else posts.
#
#   - compose/docker-compose.yml enables SEMAPHORE_SLACK_ALERT and points
#     SEMAPHORE_SLACK_URL at the ntfy topic URL on the semaphore service only —
#     the notifier is one server-wide Slack-format webhook, so both values must
#     appear exactly once. The URL's query (template=yes, priority=high, and a
#     message rendering the posted body's attachments) is what ntfy turns into
#     the push notification's text and priority.
#   - project.tf sets the per-project alert flag for the ai project only; the
#     flag is the only gate the notifier has besides the URL.
#   - templates.tf suppresses the success post for every template of the ai
#     project, so a converged run posts nothing and a failed run pages once.
#     The catalog builder covers every ai entry (templates-catalog-ai*.tf),
#     and no standalone template resource binds the ai project.
#
# Read as raw text, the same way max_parallel_tasks_contract.tftest.hcl does,
# for the reason given in fixtures/noop/main.tf.

run "ai_alert_notifier_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = length(regexall(
      "SEMAPHORE_SLACK_ALERT:[[:space:]]*\"true\"",
      file("${path.module}/../../../../../compose/docker-compose.yml")
    )) == 1
    error_message = "compose/docker-compose.yml must enable SEMAPHORE_SLACK_ALERT exactly once — Semaphore's notifier is one server-wide webhook, and it belongs on the semaphore service alone."
  }

  assert {
    condition = length(regexall(
      "SEMAPHORE_SLACK_URL:[[:space:]]*https://ntfy\\.\\$\\{DOMAIN\\}/observability\\?template=yes&priority=high&message=%7B%7Brange%20\\.attachments%7D%7D%7B%7B\\.title%7D%7D%20%7B%7B\\.text%7D%7D%7B%7Bend%7D%7D",
      file("${path.module}/../../../../../compose/docker-compose.yml")
    )) == 1
    error_message = "compose/docker-compose.yml must set SEMAPHORE_SLACK_URL exactly once: the ntfy observability topic on the DOMAIN wildcard cert, with template=yes, priority=high, and a message ranging over the Slack body's attachments so the push carries the template name and task id."
  }

  assert {
    condition = alltrue([
      can(regex(
        "alert\\s*=\\s*each\\.value\\s*==\\s*\"ai\"",
        file("${path.module}/../../../project.tf")
      )),
      !can(regex("alert\\s*=\\s*false", file("${path.module}/../../../project.tf"))),
    ])
    error_message = "project.tf must turn the notifier's alert flag on for the ai project and only the ai project: alert is the ai condition itself, and no project may hardcode the flag either way."
  }

  assert {
    condition = can(regex(
      "ansible-proxmox-ai\\s*=\\s*\"ai\"",
      file("${path.module}/../../../project.tf")
    ))
    error_message = "project.tf's repository_projects must keep mapping ansible-proxmox-ai to the ai project, or the ai catalog entries would stop being ai-project templates."
  }

  assert {
    condition = can(regex(
      "resource \"semaphoreui_project_template\" \"ansible\" \\{[\\s\\S]*?suppress_success_alerts\\s*=\\s*each\\.value\\.project\\s*==\\s*\"ai\"",
      file("${path.module}/../../../templates.tf")
    ))
    error_message = "templates.tf's catalog builder must suppress success alerts for exactly the ai project's templates — every ai entry is built by this for_each resource, and a success post would page on every converged GPU run."
  }

  assert {
    condition = alltrue([
      for loc in [
        "ansible_templates_ai",
        "ansible_templates_ai_hermes",
        "ansible_templates_ai_scheduled",
        "ansible_templates_ai_trial",
        "ansible_templates_ai_benchmark",
      ] :
      can(regex("local\\.${loc},", file("${path.module}/../../../templates-catalog.tf")))
    ])
    error_message = "templates-catalog.tf must merge every ai catalog local into ansible_templates, or some ai template would be built outside the suppress_success_alerts assignment."
  }

  assert {
    condition = length(flatten([
      for f in fileset("${path.module}/../../..", "templates-*.tf") :
      regexall("semaphoreui_project\\.each\\[\"ai\"\\]", file("${path.module}/../../../${f}"))
    ])) == 0
    error_message = "No standalone template resource may bind the ai project: templates declared outside the catalog builder would not get the ai suppress_success_alerts assignment."
  }
}
