variable "name" {
  type        = string
  description = "The Slack app name."
}

variable "description" {
  type        = string
  description = "The Slack app description."
  default     = ""
}

variable "background_color" {
  type        = string
  description = "The optional Slack app background color in #RRGGBB format."
  default     = null

  validation {
    condition     = var.background_color == null || can(regex("^#[0-9a-fA-F]{6}$", var.background_color))
    error_message = "background_color must be a six-digit hexadecimal color beginning with #."
  }
}

variable "long_description" {
  type        = string
  description = "The optional long description shown for the Slack app."
  default     = null
}

variable "agent_view" {
  type = object({
    agent_description = string
    suggested_prompts = optional(list(object({
      title   = string
      message = string
    })), [])
  })
  description = "The optional agent view shown in the Slack app home."
  default     = null
}

variable "extra_manifest" {
  type        = any
  description = "Additional Slack manifest fields to merge as an escape hatch for sections this module does not model."
  default     = {}
}

variable "bot_display_name" {
  type        = string
  description = "The Slack bot display name."
}

variable "always_online" {
  type        = bool
  description = "Whether the bot always appears online."
  default     = false
}

variable "preset" {
  type        = string
  description = "The optional scope and event preset."
  default     = null

  validation {
    condition     = var.preset == null || contains(["socket-agent", "reader", "notifier"], var.preset)
    error_message = "preset must be null, \"socket-agent\", \"reader\", or \"notifier\"."
  }
}

variable "bot_scopes" {
  type        = list(string)
  description = "The additional bot OAuth scopes."
  default     = []
}

variable "user_scopes" {
  type        = list(string)
  description = "The user OAuth scopes."
  default     = []
}

variable "bot_events" {
  type        = list(string)
  description = "The additional bot events."
  default     = []
}

variable "user_events" {
  type        = list(string)
  description = "The user events."
  default     = []
}

variable "socket_mode" {
  type        = bool
  description = "Whether the app uses Socket Mode."
  default     = true
}

variable "event_request_url" {
  type        = string
  description = "The Events API request URL used when Socket Mode is disabled."
  default     = null
}

variable "interactivity" {
  type = object({
    enabled     = bool
    request_url = optional(string)
  })
  description = "The interactivity settings."
  default = {
    enabled = false
  }
}

variable "slash_commands" {
  type = list(object({
    command       = string
    description   = string
    usage_hint    = optional(string)
    url           = optional(string)
    should_escape = optional(bool, false)
  }))
  description = "The slash commands configured for the app."
  default     = []
}

variable "app_home" {
  type = object({
    home_tab               = optional(bool, false)
    messages_tab           = optional(bool, true)
    messages_tab_read_only = optional(bool, false)
  })
  description = "The App Home tab settings."
  default     = {}
}

variable "org_deploy" {
  type        = bool
  description = "Whether organization-wide deployment is enabled."
  default     = false
}

variable "token_rotation" {
  type        = bool
  description = "Whether token rotation is enabled."
  default     = false
}
