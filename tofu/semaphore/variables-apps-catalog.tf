variable "apps_inventory_s3_uri" {
  description = "Dedicated published Apps inventory. Its apps_catalog is used by default when apps_catalog is unset. Use s3://<bucket>/apps/<area>/<unit>/<name>.json; never the shared inventory object."
  type        = string
  default     = null

  validation {
    condition     = var.apps_inventory_s3_uri == null ? true : can(regex("^s3://[a-z0-9][a-z0-9.-]*/apps/[a-zA-Z0-9_/-]+[.]json$", var.apps_inventory_s3_uri))
    error_message = "apps_inventory_s3_uri must name a JSON object under the dedicated apps/ prefix."
  }
}

variable "apps_catalog" {
  description = "Optional version 1 application catalog override. When unset, the catalog is read from apps_inventory_s3_uri; if both are unset, no scoped templates are created. Enabled apps receive all, area, and app selectors through playbooks/site.yml."
  type = object({
    version = number
    apps = map(object({
      area           = string
      enabled        = bool
      role           = string
      host_group     = string
      infrastructure = list(string)
      dependencies   = list(string)
      hostname_label = optional(string)
      auth = optional(object({
        provider     = string
        policy       = string
        bypass_paths = list(string)
      }))
      monitoring = optional(object({
        probe = object({
          path          = string
          expect_status = number
        })
      }))
    }))
    dependencies = map(object({
      infrastructure = list(string)
      role           = string
      host_group     = string
    }))
    database_consumers = optional(list(object({
      name        = string
      cluster     = string
      source_area = string
      password_secret = object({
        service  = string
        instance = string
        access   = string
        kind     = string
      })
      extensions       = optional(list(string), [])
      connection_limit = optional(number)
    })), [])
    areas = optional(map(object({
      opentofu = object({
        repo = string
        root = string
      })
      ansible = object({
        repo = string
      })
    })), {})
  })
  default = null

  validation {
    condition     = var.apps_catalog == null ? true : var.apps_catalog.version == 1
    error_message = "apps_catalog must use version 1."
  }

  validation {
    condition = var.apps_catalog == null ? true : alltrue(concat(
      [for id, app in var.apps_catalog.apps : can(regex("^[a-z_][a-z0-9_]*$", id)) && can(regex("^[a-z_][a-z0-9_]*$", app.area))],
      [for id in keys(var.apps_catalog.dependencies) : can(regex("^[a-z_][a-z0-9_]*$", id))],
    ))
    error_message = "App IDs, dependency IDs, and areas must start with a lowercase letter or underscore and contain only lowercase letters, digits, or underscores."
  }

  validation {
    condition     = var.apps_catalog == null ? true : anytrue([for app in var.apps_catalog.apps : app.enabled])
    error_message = "A supplied apps_catalog must contain at least one enabled app."
  }

  validation {
    condition = var.apps_catalog == null ? true : alltrue([
      for app in var.apps_catalog.apps : alltrue([
        for dependency in app.dependencies : contains(keys(var.apps_catalog.dependencies), dependency)
      ])
    ])
    error_message = "Every app dependency must name an entry in apps_catalog.dependencies."
  }
}

variable "apps_catalog_area_routes" {
  description = "Maps each apps_catalog area to the Ansible repository and playbook its area and app templates run."
  type = map(object({
    ansible_repo = string
    playbook     = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for area, route in var.apps_catalog_area_routes :
      can(regex("^[a-z_][a-z0-9_]*$", area)) &&
      can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", route.ansible_repo)) &&
      startswith(route.playbook, "playbooks/") && !strcontains(route.playbook, "..")
    ])
    error_message = "apps_catalog_area_routes must map valid areas to owner/repository names and playbooks under playbooks/."
  }
}
