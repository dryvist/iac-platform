terraform {
  required_version = ">= 1.8"

  required_providers {
    slackapp = {
      source  = "yumemi-inc/slackapp"
      version = "~> 0.5"
    }
  }
}
