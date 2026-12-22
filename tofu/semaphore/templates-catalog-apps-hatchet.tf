# The weekly Hatchet converge, kept in its own file because
# templates-catalog-apps-site-split.tf is at the 12 KB File Size gate. See
# templates-catalog.tf for field docs.
locals {
  ansible_templates_apps_hatchet = {
    # Installs the newest work loop login on the Hatchet worker hosts, on the
    # weekly schedule in schedules.tf.
    apps-hatchet = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "docker_ai_group,localhost"
      tags             = "hatchet_docker"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 1800
      description      = "Hatchet engine and work loop worker converge only, via --tags hatchet_docker."
    }
  }
}
