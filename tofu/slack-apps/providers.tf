# Slack app manifests as code — one slackapp_application per entry of the apps
# map, sourced from the reusable slack-app module at its released tag.
terraform {
  required_version = ">= 1.11"

  required_providers {
    slackapp = {
      source  = "yumemi-inc/slackapp"
      version = "~> 0.5"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.10"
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

provider "vault" {
  skip_child_token = true
}

# Both inputs (the apps map and the app configuration token) are read from
# OpenBao at run time, like the sibling roots. The token backs the provider
# configuration, so it is read ephemerally: it is never written to state.
ephemeral "vault_kv_secret_v2" "slack_config" {
  mount = "secrets-external"
  name  = var.slack_config_token_kv_path
}

provider "slackapp" {
  app_configuration_token = ephemeral.vault_kv_secret_v2.slack_config.data.app_config_token
}
