# Exercise the production catalog and input validation through symlinks.
# No Semaphore or Vault provider is needed to evaluate this part of the graph.
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

output "templates" {
  value = local.ansible_templates_homelab_apps
}

output "repositories" {
  value = var.ansible_repositories
}

output "catalog" {
  value = local.effective_apps_catalog
}

output "guard_count" {
  value = length(terraform_data.apps_catalog_repository_guard)
}
