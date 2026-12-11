variable "slack_app_configuration_token" {
  type        = string
  sensitive   = true
  description = "The Slack app configuration token the slackapp provider authenticates with. Supplied at run time from the secret store; never committed."
}

variable "apps" {
  description = "The Slack apps to manage, keyed by a short app slug. Every app already exists in Slack and is adopted by its app_id on the first apply."
  type = map(object({
    app_id       = string
    name         = string
    display_name = optional(string)
    description  = optional(string)
    profile      = optional(string, "socket-agent")
    extra_scopes = optional(list(string), [])
    extra_events = optional(list(string), [])
  }))

  validation {
    condition = alltrue([
      for app in var.apps : contains(["socket-agent", "notifier"], app.profile)
    ])
    error_message = "profile must be \"socket-agent\" or \"notifier\"."
  }
}
