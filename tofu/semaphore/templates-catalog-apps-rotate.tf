# Push templates for grouped secret rotation. Each entry is a scoped second
# template beside its group's converge (see templates-catalog.tf), started by
# the group's openbao-rotate-<group> run after the new values are written, so
# one converge applies every rotated value of the group.

locals {
  ansible_templates_apps_rotate = {
    # Same scope as apps-media (templates-catalog-apps-site-split.tf), plus the
    # media child run's rotation switch: every rotation unit rewrites its
    # consumer records with the values the run reads.
    apps-media-rotate = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 3600
      # rail_sec sits above extra_args: the rail contract test reads entries up to
      # the first brace, and the JSON argument carries braces.
      extra_args  = ["-e", "{\"servarr_extra_vars_override\":{\"media_rotate_credentials\":true}}"]
      description = "Media stack converge that applies rotated media credentials, via --tags media and the media rotation switch."
    }
  }
}
