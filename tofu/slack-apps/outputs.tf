output "app_ids" {
  description = "The Slack app ID for each managed app slug."
  value       = { for slug, app in module.apps : slug => app.app_id }
}
