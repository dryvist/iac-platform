# Slack app manifests as code — one slackapp_application per entry in var.apps,
# sourced from the reusable slack-app module at its released tag.
terraform {
  required_version = ">= 1.11"

  required_providers {
    slackapp = {
      source  = "yumemi-inc/slackapp"
      version = "~> 0.5"
    }
  }

  # hostname and organization are intentionally omitted so no internal FQDN
  # or org login is committed to this public repo. OpenTofu reads them from
  # TF_CLOUD_HOSTNAME / TF_CLOUD_ORGANIZATION at run time.
  cloud {
    workspaces {
      name = "slack-apps"
    }
  }
}

provider "slackapp" {
  app_configuration_token = var.slack_app_configuration_token
}
