run "grafana_plugin_sync_template_and_schedule_contract" {
  command = plan

  module {
    source = "./tests/fixtures/noop"
  }

  assert {
    condition = can(regex(
      "arguments\\s*=\\s*\\[[\\s\\S]*?\\\"playbooks/sync-grafana-plugins\\.yml\\\"",
      regex(
        "resource \\\"semaphoreui_project_template\\\" \\\"apps_sync_grafana_plugins\\\" \\{([^}]*)\\}",
        file("${path.module}/../../../templates-grafana-plugin-sync.tf")
      )[0]
    ))
    error_message = "apps_sync_grafana_plugins must pass playbooks/sync-grafana-plugins.yml to the runner."
  }

  assert {
    condition = can(regex(
      "resource \\\"semaphoreui_project_schedule\\\" \\\"apps_sync_grafana_plugins\\\" \\{[^}]*?template_id\\s*=\\s*semaphoreui_project_template[.]apps_sync_grafana_plugins[.]id[^}]*?cron_format\\s*=\\s*\\\"23 4 \\* \\* \\*\\\"[^}]*?enabled\\s*=\\s*true",
      file("${path.module}/../../../schedules.tf")
    ))
    error_message = "apps_sync_grafana_plugins must have an enabled daily schedule at 23 4 * * *."
  }
}
