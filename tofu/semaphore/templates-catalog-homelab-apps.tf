# Opt-in application scopes use the existing wrapper and ref generator.
# The playbook resolves infrastructure and dependencies from the same catalog;
# Semaphore passes one selector, never tags or a second overlapping scope.
locals {
  homelab_contracts_run_ansible = "git+https://github.com/jpe-ansible/homelab-contracts?ref=refs/tags/v5&shallow=1#run-ansible"

  apps_inventory_read         = var.apps_catalog == null && var.apps_inventory_s3_uri != null
  apps_inventory_s3_uri_parts = var.apps_inventory_s3_uri == null ? [] : split("/", trimprefix(var.apps_inventory_s3_uri, "s3://"))

  apps_inventory_catalog = var.apps_catalog != null || var.apps_inventory_s3_uri == null ? null : try(
    jsondecode(data.aws_s3_object.apps_inventory[0].body).apps_catalog,
    null,
  )
  # Both sources pass through JSON so the override and the decoded object share one type.
  effective_apps_catalog = jsondecode(var.apps_catalog != null ? jsonencode(var.apps_catalog) : jsonencode(local.apps_inventory_catalog))

  apps_catalog_version_valid = local.effective_apps_catalog == null ? var.apps_inventory_s3_uri == null : try(
    local.effective_apps_catalog.version == 1,
    false,
  )
  apps_catalog_identifiers_valid = local.effective_apps_catalog == null ? var.apps_inventory_s3_uri == null : try(alltrue(concat(
    [for id, app in local.effective_apps_catalog.apps : can(regex("^[a-z_][a-z0-9_]*$", id)) && can(regex("^[a-z_][a-z0-9_]*$", app.area))],
    [for id in keys(local.effective_apps_catalog.dependencies) : can(regex("^[a-z_][a-z0-9_]*$", id))],
  )), false)
  apps_catalog_enabled_app_valid = local.effective_apps_catalog == null ? var.apps_inventory_s3_uri == null : try(
    anytrue([for app in local.effective_apps_catalog.apps : app.enabled]),
    false,
  )
  # Required fields of the variable's object type, checked on the decoded catalog
  # too. Comparing JSON encodings rejects values of the wrong JSON type, such as
  # a boolean where a string belongs, instead of converting them.
  apps_catalog_shape_valid = local.effective_apps_catalog == null ? var.apps_inventory_s3_uri == null : try(alltrue(concat(
    [jsonencode(local.effective_apps_catalog.version) == jsonencode(tonumber(local.effective_apps_catalog.version))],
    [for app in values(local.effective_apps_catalog.apps) : alltrue([
      jsonencode(app.area) == jsonencode(tostring(app.area)),
      jsonencode(app.role) == jsonencode(tostring(app.role)),
      jsonencode(app.host_group) == jsonencode(tostring(app.host_group)),
      jsonencode(app.enabled) == jsonencode(tobool(app.enabled)),
      startswith(jsonencode(app.infrastructure), "[") && alltrue([for item in app.infrastructure : jsonencode(item) == jsonencode(tostring(item))]),
      startswith(jsonencode(app.dependencies), "[") && alltrue([for item in app.dependencies : jsonencode(item) == jsonencode(tostring(item))]),
    ])],
    [for dependency in values(local.effective_apps_catalog.dependencies) : alltrue([
      jsonencode(dependency.role) == jsonencode(tostring(dependency.role)),
      jsonencode(dependency.host_group) == jsonencode(tostring(dependency.host_group)),
      startswith(jsonencode(dependency.infrastructure), "[") && alltrue([for item in dependency.infrastructure : jsonencode(item) == jsonencode(tostring(item))]),
    ])],
  )), false)
  apps_catalog_dependencies_valid = local.effective_apps_catalog == null ? var.apps_inventory_s3_uri == null : try(alltrue([
    for app in local.effective_apps_catalog.apps : alltrue([
      for dependency in app.dependencies : contains(keys(local.effective_apps_catalog.dependencies), dependency)
    ])
  ]), false)

  # Shared runner controls are passed through env before Nix starts the command.
  # These match the shared runner controls without the monolith's media pin.
  homelab_apps_runner_environment = {
    OBJC_DISABLE_INITIALIZE_FORK_SAFETY         = "YES"
    RUN_ANSIBLE_IDENTITIES                      = "openbao-node-converge?,signer?,semaphore?,ansible-converge?,ansible?"
    RUN_ANSIBLE_SIGN_ROLE_OPENBAO_NODE_CONVERGE = "automation-ansible"
    RUN_ANSIBLE_SIGN_ROLE_ANSIBLE_CONVERGE      = "automation-ansible"
    SSH_CERT_TTL                                = "2h"
    RUN_ANSIBLE_RETIRING_IDENTITIES             = "ansible"
    RUN_ANSIBLE_WARN_NO_ISSUER                  = "1"
    RUN_ANSIBLE_EXPORT_CONVERGE_IDENTITY        = "1"
    RUN_ANSIBLE_CHECKOUT_GUARD                  = "1"
    RUN_ANSIBLE_MERGE_KNOWN_HOSTS               = "1"
    RUN_ANSIBLE_LIMIT_LOCALHOST                 = "1"
    RUN_ANSIBLE_RECAP_CHECK                     = "1"
    RUN_ANSIBLE_LOG_DIR                         = ".ansible-run-logs"
    TOFU_INVENTORY_S3_URI                       = var.apps_inventory_s3_uri
  }
  homelab_apps_runner = concat(
    ["env"],
    ["-u", "TOFU_INVENTORY_PATH", "-u", "RUN_ANSIBLE_PIN_FILE"],
    [for name, value in local.homelab_apps_runner_environment : "${name}=${value}" if value != null],
    ["nix", "run", local.homelab_contracts_run_ansible, "--"],
  )

  # try, not a conditional: apps in the published catalog may carry different optional fields.
  homelab_apps_enabled = {
    for id, app in try(local.effective_apps_catalog.apps, {}) : id => app if app.enabled
  }
  homelab_apps_scopes = local.effective_apps_catalog == null ? toset([]) : toset(concat(
    ["all"],
    [for app in local.homelab_apps_enabled : "area/${app.area}"],
    [for id, app in local.homelab_apps_enabled : "app/${app.area}/${id}"],
  ))

  homelab_apps_default_route = {
    ansible_repo = try(
      trimprefix(
        trimsuffix(var.ansible_repositories["ansible-homelab-apps"].url, ".git"),
        "https://github.com/",
      ),
      "jpe-ansible/ansible-homelab-apps",
    )
    playbook = "playbooks/site.yml"
  }

  homelab_apps_scope_routes = {
    for scope in local.homelab_apps_scopes : scope => (
      scope == "all" ? local.homelab_apps_default_route : try(
        var.apps_catalog_area_routes[split("/", scope)[1]],
        local.homelab_apps_default_route,
      )
    )
  }

  ansible_templates_homelab_apps = {
    for scope in local.homelab_apps_scopes : "homelab-apps/${scope}" => {
      repository                  = basename(local.homelab_apps_scope_routes[scope].ansible_repo)
      playbook                    = local.homelab_apps_scope_routes[scope].playbook
      runner                      = local.homelab_apps_runner
      limit                       = "all"
      mutating                    = true
      schedule_enabled            = false
      allow_override_args_in_task = false
      extra_args                  = ["-i", "inventory/hosts.yml", "-e", "apps_scope=${scope}"]
      description                 = "Application converge for ${scope}."
    }
  }
}

data "aws_s3_object" "apps_inventory" {
  count = local.apps_inventory_read ? 1 : 0

  bucket = local.apps_inventory_s3_uri_parts[0]
  key    = join("/", slice(local.apps_inventory_s3_uri_parts, 1, length(local.apps_inventory_s3_uri_parts)))
}

# The catalog variable validates direct overrides; this guard applies the same
# contract to JSON decoded from the published inventory.
resource "terraform_data" "apps_catalog_contract_guard" {
  count = local.effective_apps_catalog != null || var.apps_inventory_s3_uri != null ? 1 : 0

  lifecycle {
    precondition {
      condition     = local.apps_catalog_shape_valid
      error_message = "Every app needs area, enabled, role, host_group, infrastructure and dependencies; every dependency needs infrastructure, role and host_group."
    }
    precondition {
      condition     = local.apps_catalog_version_valid
      error_message = "apps_catalog must use version 1."
    }
    precondition {
      condition     = local.apps_catalog_identifiers_valid
      error_message = "App IDs, dependency IDs, and areas must start with a lowercase letter or underscore and contain only lowercase letters, digits, or underscores."
    }
    precondition {
      condition     = local.apps_catalog_enabled_app_valid
      error_message = "A supplied apps_catalog must contain at least one enabled app."
    }
    precondition {
      condition     = local.apps_catalog_dependencies_valid
      error_message = "Every app dependency must name an entry in apps_catalog.dependencies."
    }
  }
}

# A supplied repository map must register the app repository before opt-in;
# otherwise the ref generator would silently produce no templates.
resource "terraform_data" "apps_catalog_repository_guard" {
  count = local.effective_apps_catalog == null ? 0 : 1

  lifecycle {
    precondition {
      condition     = contains(keys(var.ansible_repositories), "ansible-homelab-apps")
      error_message = "apps_catalog requires ansible-homelab-apps in ansible_repositories."
    }
    precondition {
      condition = alltrue([
        for route in var.apps_catalog_area_routes : try(
          trimprefix(
            trimsuffix(var.ansible_repositories[basename(route.ansible_repo)].url, ".git"),
            "https://github.com/",
          ) == route.ansible_repo,
          false,
        )
      ])
      error_message = "Every apps_catalog_area_routes entry must match a repository registered in ansible_repositories using its owner/repository name."
    }
    precondition {
      condition     = var.apps_inventory_s3_uri != null
      error_message = "apps_catalog requires apps_inventory_s3_uri so application runs cannot use the shared inventory."
    }
  }
}
