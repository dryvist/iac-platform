module "apps" {
  source   = "git::https://github.com/dryvist/iac-platform.git//tofu/modules/slack-app?ref=v1.82.0"
  for_each = var.apps

  name             = each.value.name
  bot_display_name = each.value.display_name != null ? each.value.display_name : each.value.name
  description      = each.value.description != null ? each.value.description : ""
  preset           = each.value.profile
  bot_scopes       = each.value.extra_scopes
  bot_events       = each.value.extra_events
}

# Apps are created out of band (the module's create path stores the returned
# client and signing credentials in state), so every entry in var.apps imports
# its existing app by app_id. Completed imports are skipped on later applies,
# and a newly added slug adopts its app the same way.
import {
  for_each = var.apps
  to       = module.apps[each.key].slackapp_application.this
  id       = each.value.app_id
}
