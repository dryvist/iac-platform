variables {
  openbao_address       = "https://openbao.example.test"
  apps_inventory_s3_uri = "s3://inventory/apps/biz/docker/hosts.json"
  apps_catalog = {
    version = 1
    apps = merge(
      { for n in range(100) : "synthetic${n}" => {
        area           = "biz", enabled = true, role = "synthetic", host_group = "synthetic_group",
        infrastructure = ["service"], dependencies = ["postgres"]
      } },
      {
        twenty = {
          area           = "biz", enabled = true, role = "twenty", host_group = "twenty_group",
          infrastructure = ["service"], dependencies = ["postgres"]
        }
        paperless = {
          area           = "home", enabled = true, role = "paperless", host_group = "paperless_group",
          infrastructure = ["service"], dependencies = ["postgres"]
        }
        disabled = {
          area           = "unused", enabled = false, role = "disabled", host_group = "disabled_group",
          infrastructure = [], dependencies = []
        }
      },
    )
    dependencies = {
      postgres = { infrastructure = ["database"], role = "postgres", host_group = "postgres_group" }
    }
  }
}

run "absent_catalog_changes_nothing" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables { apps_catalog = null }

  assert {
    condition     = length(output.templates) == 0 && output.guard_count == 0
    error_message = "An absent catalog must create neither templates nor a guard resource."
  }
}

run "scales_across_areas" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }

  assert {
    condition     = length(output.templates) == 105 && output.guard_count == 1
    error_message = "102 enabled apps in 2 areas must produce 105 templates (one all, two areas, 102 apps)."
  }

  assert {
    condition = alltrue([
      for scope in concat(["all", "area/biz", "area/home", "app/biz/twenty", "app/home/paperless"], [for n in range(100) : "app/biz/synthetic${n}"]) :
      output.templates["homelab-apps/${scope}"].extra_args == ["-i", "inventory/hosts.yml", "-e", "apps_scope=${scope}"]
    ])
    error_message = "Every generated template must pass exactly its single apps_scope selector."
  }

  assert {
    condition = alltrue([
      for template in output.templates :
      template.repository == "ansible-homelab-apps" && template.playbook == "playbooks/site.yml" &&
      template.limit == "all" && template.mutating && !template.schedule_enabled && !template.allow_override_args_in_task &&
      !can(template.tags)
    ])
    error_message = "Catalog templates must use the site entry point and all-host limit, remain unscheduled, and forbid scope overrides and tags."
  }

  assert {
    condition = alltrue([
      for template in output.templates :
      slice(template.runner, 0, 2) == ["nix", "run"] &&
      slice(template.runner, length(template.runner) - 6, length(template.runner)) == [
        "--unset-env-var", "TOFU_INVENTORY_PATH", "--unset-env-var", "RUN_ANSIBLE_PIN_FILE",
        "git+https://github.com/jpe-ansible/homelab-contracts?ref=refs/tags/v5&shallow=1#run-ansible", "--",
      ] &&
      alltrue([for arg in template.runner : !can(regex("^[A-Za-z_][A-Za-z0-9_]*=", arg))]) &&
      !contains(template.runner, "./scripts/run-ansible.sh") &&
      template.runner[index(template.runner, "TOFU_INVENTORY_S3_URI") + 1] == var.apps_inventory_s3_uri
    ])
    error_message = "Apps must run the shared Nix runner without bare assignments, clear monolith inventory/media inputs, and select the dedicated inventory URI."
  }

  assert {
    condition = alltrue([
      for name, value in {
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
      } :
      output.templates["homelab-apps/all"].runner[index(output.templates["homelab-apps/all"].runner, name) - 1] == "--set-env-var" &&
      output.templates["homelab-apps/all"].runner[index(output.templates["homelab-apps/all"].runner, name) + 1] == value
    ])
    error_message = "The shared runner must receive the existing certificate, checkout, localhost, recap, and log controls as native Nix environment flags."
  }

  assert {
    condition = (
      !contains(keys(output.templates), "homelab-apps/app/unused/disabled") &&
      !contains(keys(output.templates), "homelab-apps/area/unused") &&
      output.repositories["ansible-homelab-apps"].url == "https://github.com/jpe-ansible/ansible-homelab-apps.git" &&
      output.repositories["ansible-homelab-apps"].branch == "main"
    )
    error_message = "Disabled apps and their otherwise empty areas must not get templates; the default repository must be registered."
  }
}

run "missing_repository_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables { ansible_repositories = {} }
  expect_failures = [terraform_data.apps_catalog_repository_guard]
}

run "missing_apps_inventory_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables { apps_inventory_s3_uri = null }
  expect_failures = [terraform_data.apps_catalog_repository_guard]
}

run "shared_inventory_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables { apps_inventory_s3_uri = "s3://inventory/ansible_inventory.json" }
  expect_failures = [var.apps_inventory_s3_uri]
}

run "unsupported_version_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables { apps_catalog = { version = 2, apps = {}, dependencies = {} } }
  expect_failures = [var.apps_catalog]
}

run "unsafe_app_key_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1, dependencies = {}
      apps = {
        "twenty/other" = {
          area           = "biz", enabled = true, role = "twenty", host_group = "twenty_group",
          infrastructure = [], dependencies = []
        }
      }
    }
  }
  expect_failures = [var.apps_catalog]
}

run "overlapping_area_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1, dependencies = {}
      apps = {
        twenty = {
          area           = "biz,home", enabled = true, role = "twenty", host_group = "twenty_group",
          infrastructure = [], dependencies = []
        }
      }
    }
  }
  expect_failures = [var.apps_catalog]
}

run "missing_dependency_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1, dependencies = {}
      apps = {
        twenty = {
          area           = "biz", enabled = true, role = "twenty", host_group = "twenty_group",
          infrastructure = [], dependencies = ["postgres"]
        }
      }
    }
  }
  expect_failures = [var.apps_catalog]
}

run "hyphenated_identifier_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1, dependencies = {}
      apps = {
        "twenty-other" = {
          area           = "biz", enabled = true, role = "twenty", host_group = "twenty_group",
          infrastructure = ["database-host"], dependencies = []
        }
      }
    }
  }
  expect_failures = [var.apps_catalog]
}

run "empty_catalog_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables { apps_catalog = { version = 1, apps = {}, dependencies = {} } }
  expect_failures = [var.apps_catalog]
}

run "underscores_and_infrastructure_hyphens_accepted" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1
      dependencies = {
        _postgres = { infrastructure = ["database-host"], role = "postgres", host_group = "postgres_group" }
      }
      apps = {
        _twenty = {
          area           = "_biz", enabled = true, role = "twenty", host_group = "twenty_group",
          infrastructure = ["application-host"], dependencies = ["_postgres"]
        }
      }
    }
  }
  assert {
    condition     = output.templates["homelab-apps/app/_biz/_twenty"].extra_args == ["-i", "inventory/hosts.yml", "-e", "apps_scope=app/_biz/_twenty"]
    error_message = "Underscore identifiers and hyphenated infrastructure IDs must remain valid."
  }
}

run "disabled_catalog_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1, dependencies = {}
      apps = {
        twenty = {
          area           = "biz", enabled = false, role = "twenty", host_group = "twenty_group",
          infrastructure = [], dependencies = []
        }
      }
    }
  }
  expect_failures = [var.apps_catalog]
}

run "generator_integration" {
  command = plan
  module { source = "./tests/fixtures/noop" }

  assert {
    condition = (
      strcontains(file("${path.module}/../../../templates-catalog.tf"), "local.ansible_templates_homelab_apps,") &&
      can(regex("ansible-homelab-apps\\s*=\\s*\"apps\"", file("${path.module}/../../../project.tf"))) &&
      strcontains(file("${path.module}/../../../templates.tf"), "[\"--limit\", \"$${each.value.limit},localhost\"]") &&
      strcontains(file("${path.module}/../../../templates.tf"), "try(each.value.allow_override_args_in_task, true)")
      && strcontains(file("${path.module}/../../../templates.tf"), "try(each.value.runner, [\"./scripts/run-ansible.sh\"])")
    )
    error_message = "The production generator must consume the catalog in the apps project, retain localhost, and enforce its override policy."
  }
}
