# Opt-in application scopes use the existing wrapper and ref generator.
# The playbook resolves infrastructure and dependencies from the same catalog;
# Semaphore passes one selector, never tags or a second overlapping scope.
locals {
  homelab_contracts_run_ansible = "git+https://github.com/jpe-ansible/homelab-contracts?ref=refs/tags/v5&shallow=1#run-ansible"

  # Native Nix environment flags avoid the wrapper's NAME=value survey parser.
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
    ["nix", "run"],
    flatten([for name, value in local.homelab_apps_runner_environment : ["--set-env-var", name, value]]),
    ["--unset-env-var", "TOFU_INVENTORY_PATH", "--unset-env-var", "RUN_ANSIBLE_PIN_FILE"],
    [local.homelab_contracts_run_ansible, "--"],
  )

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

# A supplied repository map must register the app repository before opt-in;
# otherwise the ref generator would silently produce no templates.
resource "terraform_data" "apps_catalog_repository_guard" {
  count = var.apps_catalog == null ? 0 : 1

  lifecycle {
    precondition {
      condition     = contains(keys(var.ansible_repositories), "ansible-homelab-apps")
      error_message = "apps_catalog requires ansible-homelab-apps in ansible_repositories."
    }
    precondition {
      condition     = var.apps_inventory_s3_uri != null
      error_message = "apps_catalog requires apps_inventory_s3_uri so application runs cannot use the shared inventory."
    }
  }
}
