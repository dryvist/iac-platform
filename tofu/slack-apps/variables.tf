variable "slack_apps_kv_path" {
  type        = string
  default     = "slack/apps"
  description = "KV v2 path under the config mount that holds the apps map as its JSON payload. The payload decodes directly to a map keyed by a short app slug: { \"<slug>\": { \"app_id\": string, \"name\": string, \"display_name\": string (optional, falls back to name), \"description\": string (optional), \"profile\": \"socket-agent\" | \"notifier\" (optional, default \"socket-agent\"), \"extra_scopes\": list(string) (optional, default []), \"extra_events\": list(string) (optional, default []) } }."
}

variable "slack_config_token_kv_path" {
  type        = string
  default     = "slack/workspace/config"
  description = "KV v2 path under the secrets-external mount that holds the Slack app configuration token under the app_config_token key, kept fresh by the workspace token rotation. Read ephemerally; never written to state."
}

variable "apps" {
  description = "Optional override for the apps map read from OpenBao through slack_apps_kv_path; set by tests instead of a secret. Every app already exists in Slack and is adopted by its app_id on the first apply."
  type = map(object({
    app_id       = string
    name         = string
    display_name = optional(string)
    description  = optional(string)
    profile      = optional(string, "socket-agent")
    extra_scopes = optional(list(string), [])
    extra_events = optional(list(string), [])
  }))
  default = null

  validation {
    condition = var.apps == null || alltrue([
      for app in var.apps : contains(["socket-agent", "notifier"], app.profile)
    ])
    error_message = "profile must be \"socket-agent\" or \"notifier\"."
  }
}
