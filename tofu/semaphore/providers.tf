# Semaphore's object graph as code — the project, repositories, inventories,
# environments, templates and schedules that were previously a manual UI
# checklist in docs/runbook.md.
#
# This root declares its own REST API-managed application state. Terrakube
# organization and workspace configuration lives in a separate repository.
# The API credential is read ephemerally from OpenBao so it never lands in
# state.
terraform {
  required_version = ">= 1.11"

  required_providers {
    # Vendor namespace. The 0.3.x releases are cut by Semaphore's own author and
    # the provider is tested against the three most recent Semaphore minor lines
    # (v2.16-v2.18); the deployed pin is SEMAPHORE_VERSION in compose/.env.example.
    # Bump the provider and the server pin together, not independently.
    #
    # Known and accepted: the provider's README describes itself as
    # "AI-supported, not actively maintained", and its client is generated from
    # a patched copy of upstream's OpenAPI spec. The mitigation is the drift
    # audit in each resource file — every settable attribute is enumerated and
    # declared, so a server-side change surfaces as a plan diff rather than as
    # silent drift.
    semaphoreui = {
      source  = "semaphoreui/semaphore"
      version = "~> 0.3.9"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.10"
    }
  }

  # hostname and organization are intentionally omitted so no internal FQDN or
  # org login is committed to this public repo. OpenTofu reads them from
  # TF_CLOUD_HOSTNAME / TF_CLOUD_ORGANIZATION at run time.
  cloud {
    workspaces {
      name = "iac-platform-semaphore"
    }
  }
}

provider "vault" {
  skip_child_token = true
}

# The API token is minted by scripts/provision-semaphore-token.sh against the
# local break-glass admin. Read ephemerally: it is never written to state.
#
# secret/apps/<app>, not the platform subtree: this is an application
# credential, and `apps` is the tier the OpenBao access model actually grants a
# write leaf on. Storing it under `platform` would have required widening that
# model to write one field into a subtree deliberately kept read-only.
ephemeral "vault_kv_secret_v2" "semaphore" {
  mount = "secret"
  name  = "apps/semaphore"
}

ephemeral "vault_kv_secret_v2" "object_storage" {
  count = local.apps_inventory_read ? 1 : 0

  mount = "secret"
  name  = "platform/object-storage"
}

# shortcut: without a published inventory to read, the provider gets placeholder
# settings and is never called; a root that reads one gets the real credential.
provider "aws" {
  region                      = try(ephemeral.vault_kv_secret_v2.object_storage[0].data.S3_REGION, "us-east-1")
  access_key                  = try(ephemeral.vault_kv_secret_v2.object_storage[0].data.S3_ACCESS_KEY_ID, "unused")
  secret_key                  = try(ephemeral.vault_kv_secret_v2.object_storage[0].data.S3_SECRET_ACCESS_KEY, "unused")
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
  skip_requesting_account_id  = true

  endpoints {
    s3 = try(ephemeral.vault_kv_secret_v2.object_storage[0].data.S3_ENDPOINT, null)
  }
}

# One address in, every other endpoint derived from it.
#
# `openbao_address` is the only value this root cannot work out for itself, and
# it is already present in the run environment as the store address the dynamic
# credential flow uses — same value, same place, already non-sensitive. Passing
# it as TF_VAR_openbao_address therefore discloses nothing that is not there
# already, which is what makes this the cheapest option available: no secret
# document to read, no policy to widen, and nothing new in state.
#
# Everything else composes from the base domain carried inside it. Deriving
# rather than accepting a second variable keeps the two endpoints from drifting
# apart, which is the failure a pair of independently-supplied URLs invites.
locals {
  # "https://openbao.<domain>" -> "<domain>". Anchored on the scheme and the
  # leading label so a value that is not the store's own address fails the
  # validation below rather than silently producing a wrong hostname.
  base_domain = replace(local.openbao_address, "/^https://openbao\\./", "")

  openbao_address        = var.openbao_address
  semaphore_api_base_url = coalesce(var.semaphore_api_base_url, "https://semaphore.${local.base_domain}/api")
}

# A derivation that silently produced a wrong hostname would point the provider
# at something that is not this estate's API, so it fails at plan time instead.
resource "terraform_data" "derived_endpoint_guard" {
  lifecycle {
    precondition {
      condition     = local.base_domain != local.openbao_address && length(local.base_domain) > 0
      error_message = "openbao_address must look like https://openbao.<domain>; the Semaphore endpoint is derived from the domain inside it."
    }
  }
}

provider "semaphoreui" {
  api_base_url = local.semaphore_api_base_url
  api_token    = ephemeral.vault_kv_secret_v2.semaphore.data.semaphore_api_token
}
