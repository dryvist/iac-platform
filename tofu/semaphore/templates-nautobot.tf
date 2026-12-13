# Nautobot collection templates: sync-in, sync-out, the collection drift check
# and the Homebox feed. Declared apart from templates.tf to keep each file under
# the size limit.

resource "semaphoreui_project_template" "nautobot_sync_in" {
  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_repository.ansible["apps/ansible-proxmox-apps"].id
  inventory_id   = semaphoreui_project_inventory.homelab_nautobot.id
  environment_id = semaphoreui_project_environment.homelab["apps"].id
  view_id        = semaphoreui_project_view.each["apps/deployed"].id

  name        = "nautobot-sync-in"
  description = "Runs the Nautobot collection sync-in playbook."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/nautobot-sync-in.yml",
    "--limit", "localhost",
  ]

  # Allows a task launch (UI or API) to add to `arguments`. Upstream appends the
  # task's arguments after the template's own, which always come first
  # (services/tasks getShellArgs), so they cannot displace the playbook or the
  # --limit — this is what lets a run choose its components and turn off
  # plan-only with -e.
  allow_override_args_in_task = true
  suppress_success_alerts     = false
}

resource "semaphoreui_project_template" "nautobot_sync_out" {
  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_repository.ansible["apps/ansible-proxmox-apps"].id
  inventory_id   = semaphoreui_project_inventory.homelab_nautobot.id
  environment_id = semaphoreui_project_environment.homelab["apps"].id
  view_id        = semaphoreui_project_view.each["apps/deployed"].id

  name        = "nautobot-sync-out"
  description = "Runs the Nautobot collection sync-out export playbook."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/nautobot-sync-out.yml",
    "--limit", "localhost",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = false
}

resource "semaphoreui_project_template" "nautobot_drift_collection" {
  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_repository.ansible["apps/ansible-proxmox-apps"].id
  inventory_id   = semaphoreui_project_inventory.homelab_nautobot.id
  environment_id = semaphoreui_project_environment.homelab["apps"].id
  view_id        = semaphoreui_project_view.each["apps/deployed"].id

  name        = "nautobot-drift-collection"
  description = "Runs the collection-based Nautobot drift playbook."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/nautobot-drift.yml",
    "--limit", "localhost",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = false
}

# Nautobot -> Homebox feed. The playbook's default is a render-only run that logs
# the feed size and calls nothing in Homebox. The survey value `true` makes it
# read the Homebox API key and post the import. Manual only: no schedule reaches
# it. The develop twin lets a change be run before the next release moves the
# deployed ref.
locals {
  homebox_feed_refs = {
    deployed = {
      repository  = "apps/ansible-proxmox-apps"
      view        = "apps/deployed"
      name        = "homebox-feed"
      description = "Feeds Homebox from Nautobot. Renders only, unless the apply survey value is true."
    }
    develop = {
      repository  = "apps/ansible-proxmox-apps@develop"
      view        = "apps/develop"
      name        = "homebox-feed @ develop"
      description = "Feeds Homebox from Nautobot. Renders only, unless the apply survey value is true. Runs the develop ref, on demand only."
    }
  }
}

resource "semaphoreui_project_template" "homebox_feed" {
  for_each = local.homebox_feed_refs

  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_repository.ansible[each.value.repository].id
  inventory_id   = semaphoreui_project_inventory.homelab_nautobot.id
  environment_id = semaphoreui_project_environment.homelab["apps"].id
  view_id        = semaphoreui_project_view.each[each.value.view].id

  name        = each.value.name
  description = each.value.description

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/homebox-feed.yml",
    "--limit", "localhost",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = false

  # The wrapper turns the bare name=value argument into an Ansible extra var.
  # Left unset, the playbook's own default (false) applies.
  survey_vars = [
    {
      name        = "homebox_feed_apply"
      title       = "Apply to Homebox"
      description = "true posts the import to Homebox. false, or unset, renders the feed and logs its size."
      required    = false
      type        = "enum"
      enum_values = {
        "false" = "false"
        "true"  = "true"
      }
    },
  ]
}
