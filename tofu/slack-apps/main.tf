# The apps map is stored as a JSON payload in OpenBao. Optional keys fall back
# to the same defaults the apps override declares; the module's preset
# validation rejects unknown profile values at plan time.
# A generic read: the apps map keys feed for_each, so it cannot come from an ephemeral read.
data "vault_generic_secret" "apps" {
  count = var.apps == null ? 1 : 0
  path  = "config/${var.slack_apps_kv_path}"
}

locals {
  apps_from_secret = {
    for slug, app in var.apps == null ? jsondecode(nonsensitive(data.vault_generic_secret.apps[0].data_json)) : {} : slug => {
      app_id       = app.app_id
      name         = app.name
      display_name = try(app.display_name, null)
      description  = try(app.description, null)
      profile      = coalesce(try(app.profile, null), "socket-agent")
      extra_scopes = try(app.extra_scopes, [])
      extra_events = try(app.extra_events, [])
    }
  }

  apps = var.apps != null ? var.apps : local.apps_from_secret
}

module "apps" {
  source   = "git::https://github.com/dryvist/iac-platform.git//tofu/modules/slack-app?ref=v1.84.0"
  for_each = local.apps

  name             = each.value.name
  bot_display_name = each.value.display_name != null ? each.value.display_name : each.value.name
  description      = each.value.description != null ? each.value.description : ""
  preset           = each.value.profile
  bot_scopes       = each.value.extra_scopes
  bot_events       = each.value.extra_events
}

# Apps are created out of band (the module's create path stores the returned
# client and signing credentials in state), so every entry of the apps map
# imports its existing app by app_id. Completed imports are skipped on later
# applies, and a newly added slug adopts its app the same way.
import {
  for_each = local.apps
  to       = module.apps[each.key].slackapp_application.this
  id       = each.value.app_id
}
