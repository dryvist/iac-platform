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

mock_provider "aws" {}

run "absent_catalog_changes_nothing" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog          = null
    apps_inventory_s3_uri = null
  }

  assert {
    condition     = length(output.templates) == 0 && output.guard_count == 0
    error_message = "An absent catalog must create neither templates nor a guard resource."
  }
}

run "published_inventory_creates_catalog_templates" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog          = null
    apps_inventory_s3_uri = "s3://inventory/apps/example/compose/hosts.json"
  }

  override_data {
    target = data.aws_s3_object.apps_inventory
    values = {
      body = <<-JSON
        {
          "apps_catalog": {
            "version": 1,
            "dependencies": {},
            "apps": {
              "sample": {
                "area": "example",
                "enabled": true,
                "role": "sample",
                "host_group": "sample_group",
                "infrastructure": [],
                "dependencies": []
              }
            }
          }
        }
        JSON
    }
  }

  assert {
    condition = (
      length(output.templates) == 3 &&
      alltrue([
        for scope in ["all", "area/example", "app/example/sample"] :
        output.templates["homelab-apps/${scope}"].repository == "ansible-homelab-apps"
      ])
    )
    error_message = "A published one-app catalog must create the all, area, and app templates in the apps repository."
  }
}

run "published_apps_may_carry_different_optional_fields" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog          = null
    apps_inventory_s3_uri = "s3://inventory/apps/example/compose/hosts.json"
  }

  override_data {
    target = data.aws_s3_object.apps_inventory
    values = {
      body = <<-JSON
        {
          "apps_catalog": {
            "version": 1,
            "dependencies": {},
            "apps": {
              "plain": {
                "area": "example",
                "enabled": true,
                "role": "plain",
                "host_group": "plain_group",
                "infrastructure": [],
                "dependencies": [],
                "build_host": null
              },
              "built": {
                "area": "example",
                "enabled": true,
                "role": "built",
                "host_group": "built_group",
                "infrastructure": [],
                "dependencies": [],
                "build_host": { "address": "192.0.2.10", "user": "builder" }
              }
            }
          }
        }
        JSON
    }
  }

  assert {
    condition     = length(output.templates) == 4
    error_message = "Two apps in one area must produce four templates, whatever optional fields each app carries."
  }
}

run "malformed_published_catalog_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog          = null
    apps_inventory_s3_uri = "s3://inventory/apps/example/compose/hosts.json"
  }

  override_data {
    target = data.aws_s3_object.apps_inventory
    values = {
      body = <<-JSON
        {
          "apps_catalog": {
            "version": 2,
            "dependencies": {},
            "apps": {
              "sample": {
                "area": "example",
                "enabled": true,
                "role": "sample",
                "host_group": "sample_group",
                "infrastructure": [],
                "dependencies": []
              }
            }
          }
        }
        JSON
    }
  }

  expect_failures = [terraform_data.apps_catalog_contract_guard]
}

run "scales_across_areas" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }

  assert {
    condition     = length(output.templates) == 105 && output.guard_count == 1
    error_message = "102 enabled apps in 2 areas must produce 105 templates (one all, two areas, 102 apps)."
  }

  assert {
    condition = (
      length(output.catalog.database_consumers) == 0 &&
      length(output.catalog.areas) == 0 &&
      output.catalog.apps.twenty.hostname_label == null &&
      output.catalog.apps.twenty.auth == null &&
      output.catalog.apps.twenty.monitoring == null
    )
    error_message = "Omitted catalog extensions must normalize to their empty or null defaults."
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
    condition = (
      output.templates["homelab-apps/all"].repository == "ansible-homelab-apps" &&
      output.templates["homelab-apps/all"].playbook == "playbooks/site.yml" &&
      output.templates["homelab-apps/area/biz"].repository == "ansible-homelab-apps" &&
      output.templates["homelab-apps/area/biz"].playbook == "playbooks/site.yml" &&
      output.templates["homelab-apps/app/biz/twenty"].repository == "ansible-homelab-apps" &&
      output.templates["homelab-apps/app/biz/twenty"].playbook == "playbooks/site.yml" &&
      output.templates["homelab-apps/all"].runner == output.templates["homelab-apps/area/biz"].runner &&
      output.templates["homelab-apps/all"].runner == output.templates["homelab-apps/app/biz/twenty"].runner
    )
    error_message = "The all, Biz area, and Twenty app templates must each select their catalog route."
  }

  assert {
    condition = alltrue([
      for template in output.templates :
      slice(template.runner, 0, 5) == ["env", "-u", "TOFU_INVENTORY_PATH", "-u", "RUN_ANSIBLE_PIN_FILE"] &&
      slice(template.runner, length(template.runner) - 4, length(template.runner)) == [
        "nix", "run", "git+https://github.com/jpe-ansible/homelab-contracts?ref=refs/tags/v5&shallow=1#run-ansible", "--",
      ] &&
      !contains(template.runner, "./scripts/run-ansible.sh") &&
      contains(template.runner, "TOFU_INVENTORY_S3_URI=${var.apps_inventory_s3_uri}")
    ])
    error_message = "Apps must set the shared environment before the Nix runner, clear monolith inventory/media inputs, and select the dedicated inventory URI."
  }

  assert {
    condition = alltrue([
      for scope in ["all", "area/biz", "app/biz/twenty"] : alltrue([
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
        contains(output.templates["homelab-apps/${scope}"].runner, "${name}=${value}")
      ])
    ])
    error_message = "All three target scopes must keep the shared runner's telemetry, identity, certificate, checkout, localhost, and recap controls before Nix runs."
  }

  assert {
    condition = (
      !contains(keys(output.templates), "homelab-apps/app/unused/disabled") &&
      !contains(keys(output.templates), "homelab-apps/area/unused") &&
      output.repositories["ansible-homelab-apps"].url == "https://github.com/jpe-ansible/ansible-homelab-apps.git" &&
      output.repositories["ansible-homelab-apps"].branch == "v0"
    )
    error_message = "Disabled apps and their otherwise empty areas must not get templates; the default repository must be registered."
  }
}

run "accepts_extended_catalog_fields" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog = {
      version = 1
      apps = {
        twenty = {
          area           = "biz"
          enabled        = true
          role           = "twenty"
          host_group     = "twenty_group"
          infrastructure = ["service"]
          dependencies   = ["postgres"]
          hostname_label = "twenty"
          auth = {
            provider     = "authelia"
            policy       = "twenty"
            bypass_paths = ["/healthz"]
          }
          monitoring = {
            probe = {
              path          = "/healthz"
              expect_status = 200
            }
          }
        }
      }
      dependencies = {
        postgres = { infrastructure = ["database"], role = "postgres", host_group = "postgres_group" }
      }
      database_consumers = [
        {
          name        = "twenty"
          cluster     = "apps"
          source_area = "biz"
          password_secret = {
            service  = "postgres"
            instance = "apps"
            access   = "read"
            kind     = "database"
          }
          extensions       = ["pg_trgm"]
          connection_limit = 12
        },
        {
          name        = "minimal"
          cluster     = "apps"
          source_area = "biz"
          password_secret = {
            service  = "postgres"
            instance = "apps"
            access   = "read"
            kind     = "database"
          }
        },
      ]
      areas = {
        biz = {
          opentofu = { repo = "dryvist/tf-homelab-apps", root = "areas/biz" }
          ansible  = { repo = "dryvist/ansible-homelab-apps" }
        }
      }
    }
    apps_catalog_area_routes = {
      biz = {
        ansible_repo = "dryvist/ansible-proxmox-apps"
        playbook     = "playbooks/validate-pipeline.yml"
      }
    }
  }

  assert {
    condition = (
      output.catalog.apps.twenty.hostname_label == "twenty" &&
      jsonencode(output.catalog.apps.twenty.auth) == jsonencode({
        bypass_paths = ["/healthz"], policy = "twenty", provider = "authelia"
      }) &&
      jsonencode(output.catalog.apps.twenty.monitoring.probe) == jsonencode({ expect_status = 200, path = "/healthz" }) &&
      jsonencode(output.catalog.database_consumers[0].password_secret) == jsonencode({
        access = "read", instance = "apps", kind = "database", service = "postgres"
      }) &&
      tolist(output.catalog.database_consumers[0].extensions) == tolist(["pg_trgm"]) &&
      output.catalog.database_consumers[0].connection_limit == 12 &&
      length(output.catalog.database_consumers[1].extensions) == 0 &&
      output.catalog.database_consumers[1].connection_limit == null &&
      jsonencode(output.catalog.areas.biz.opentofu) == jsonencode({ repo = "dryvist/tf-homelab-apps", root = "areas/biz" }) &&
      output.catalog.areas.biz.ansible.repo == "dryvist/ansible-homelab-apps"
    )
    error_message = "All extended application, database-consumer, and area fields must survive object conversion."
  }

  assert {
    condition = (
      output.templates["homelab-apps/area/biz"].repository == "ansible-proxmox-apps" &&
      output.templates["homelab-apps/area/biz"].playbook == "playbooks/validate-pipeline.yml" &&
      output.templates["homelab-apps/app/biz/twenty"].repository == "ansible-proxmox-apps"
    )
    error_message = "Area and app templates must continue to use apps_catalog_area_routes."
  }
}

run "area_route_selects_repository_and_playbook" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog_area_routes = {
      biz = {
        ansible_repo = "dryvist/ansible-proxmox-apps"
        playbook     = "playbooks/validate-pipeline.yml"
      }
    }
  }

  assert {
    condition = (
      output.templates["homelab-apps/all"].repository == "ansible-homelab-apps" &&
      output.templates["homelab-apps/area/biz"].repository == "ansible-proxmox-apps" &&
      output.templates["homelab-apps/area/biz"].playbook == "playbooks/validate-pipeline.yml" &&
      output.templates["homelab-apps/app/biz/twenty"].repository == "ansible-proxmox-apps" &&
      output.templates["homelab-apps/app/biz/twenty"].playbook == "playbooks/validate-pipeline.yml"
    )
    error_message = "Area routing must select the configured repository and playbook for area and app scopes without changing the all-apps route."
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
      strcontains(file("${path.module}/../../../templates.tf"), "[\"--limit\", each.value.limit == \"localhost\" ? \"localhost\" : \"$${each.value.limit},localhost\"]") &&
      strcontains(file("${path.module}/../../../templates.tf"), "try(each.value.allow_override_args_in_task, true)")
      && strcontains(file("${path.module}/../../../templates.tf"), "try(each.value.runner, [\"./scripts/run-ansible.sh\"])")
    )
    error_message = "The production generator must consume the catalog in the apps project, retain localhost, and enforce its override policy."
  }
}

run "published_catalog_missing_required_field_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog          = null
    apps_inventory_s3_uri = "s3://inventory/apps/example/compose/hosts.json"
  }

  override_data {
    target = data.aws_s3_object.apps_inventory
    values = {
      body = <<-JSON
        {
          "apps_catalog": {
            "version": 1,
            "dependencies": {},
            "apps": {
              "sample": {
                "area": "example",
                "enabled": true,
                "host_group": "sample_group",
                "infrastructure": [],
                "dependencies": []
              }
            }
          }
        }
        JSON
    }
  }

  expect_failures = [terraform_data.apps_catalog_contract_guard]
}

run "published_catalog_wrong_json_type_rejected" {
  command = plan
  module { source = "./tests/fixtures/apps-catalog" }
  variables {
    apps_catalog          = null
    apps_inventory_s3_uri = "s3://inventory/apps/example/compose/hosts.json"
  }

  override_data {
    target = data.aws_s3_object.apps_inventory
    values = {
      body = <<-JSON
        {
          "apps_catalog": {
            "version": 1,
            "dependencies": {},
            "apps": {
              "sample": {
                "area": true,
                "enabled": true,
                "role": "sample",
                "host_group": "sample_group",
                "infrastructure": [],
                "dependencies": []
              }
            }
          }
        }
        JSON
    }
  }

  expect_failures = [terraform_data.apps_catalog_contract_guard]
}
