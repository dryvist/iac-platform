output "app_id" {
  description = "The Slack app ID."
  value       = slackapp_application.this.id
}

output "manifest_json" {
  description = "The rendered Slack app manifest JSON."
  value       = jsonencode(local.manifest)
}

output "effective_bot_scopes" {
  description = "The sorted, deduplicated bot OAuth scopes."
  value       = local.effective_bot_scopes
}

output "effective_bot_events" {
  description = "The sorted, deduplicated bot events."
  value       = local.effective_bot_events
}
