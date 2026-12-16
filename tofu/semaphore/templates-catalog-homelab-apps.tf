# Opt-in application scopes use the existing wrapper and ref generator.
# The playbook resolves infrastructure and dependencies from the same catalog;
# Semaphore passes one selector, never tags or a second overlapping scope.
locals {
  homelab_apps_enabled = var.apps_catalog == null ? {} : {
    for id, app in var.apps_catalog.apps : id => app if app.enabled
  }
  homelab_apps_scopes = var.apps_catalog == null ? toset([]) : toset(concat(
    ["all"],
    [for app in local.homelab_apps_enabled : "area/${app.area}"],
    [for id, app in local.homelab_apps_enabled : "app/${app.area}/${id}"],
  ))

  ansible_templates_homelab_apps = {
    for scope in local.homelab_apps_scopes : "homelab-apps/${scope}" => {
      repository                  = "ansible-homelab-apps"
      playbook                    = "playbooks/site.yml"
      limit                       = "all"
      mutating                    = true
      schedule_enabled            = false
      allow_override_args_in_task = false
      extra_args                  = ["-e", "apps_scope=${scope}"]
      description                 = "Application converge for ${scope}."
    }
  }
}

# A supplied repository map must register the app repository before opt-in;
# otherwise the ref generator would silently produce no templates.
resource "terraform_data" "apps_catalog_repository_guard" {
  count = var.apps_catalog == null ? 0 : 1

  lifecycle {
    precondition {
      condition     = contains(keys(var.ansible_repositories), "ansible-homelab-apps")
      error_message = "apps_catalog requires ansible-homelab-apps in ansible_repositories."
    }
  }
}
