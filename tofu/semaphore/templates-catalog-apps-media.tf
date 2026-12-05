# Chunked media converges, kept in their own file because
# templates-catalog-apps-site-split.tf is at the 12 KB File Size gate. See
# templates-catalog.tf for field docs.
#
# Each chunk is apps-media's scope narrowed by servarr_tags_override: the
# parent playbook forwards that list to the media child playbook as its
# --tags, so one chunk converges one part of the media stack under its own
# rail. rail_sec sits above extra_args in every entry: the rail contract test
# reads entries up to the first brace, and the JSON arguments carry braces.
locals {
  ansible_templates_apps_media = {
    # 2026-12-05: rail above ten minutes because this chunk's container connection has no pipelining.
    apps-media-download = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 2400
      extra_args       = ["--extra-vars", jsonencode({ servarr_tags_override = ["download_vpn"] })]
      description      = "Media download chunk converge only (download_vpn), via --tags media with servarr_tags_override."
    }

    apps-media-pvr = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 600
      extra_args       = ["--extra-vars", jsonencode({ servarr_tags_override = ["sonarr", "radarr", "lidarr"] })]
      description      = "Media PVR chunk converge only (sonarr, radarr, lidarr), via --tags media with servarr_tags_override."
    }

    apps-media-library = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 600
      extra_args       = ["--extra-vars", jsonencode({ servarr_tags_override = ["plex", "seerr", "sortarr", "audiobookshelf"] })]
      description      = "Media library chunk converge only (plex, seerr, sortarr, audiobookshelf), via --tags media with servarr_tags_override."
    }

    apps-media-wiring = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 600
      extra_args       = ["--extra-vars", jsonencode({ servarr_tags_override = ["servarr_wiring", "configarr"] })]
      description      = "Media wiring chunk converge only (servarr_wiring, configarr), via --tags media with servarr_tags_override."
    }

    apps-media-tools = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 600
      extra_args       = ["--extra-vars", jsonencode({ servarr_tags_override = ["media_exporter", "cleanuparr", "unpackerr", "sqlite_backup", "lxc_mount_masks"] })]
      description      = "Media tools chunk converge only (media_exporter, cleanuparr, unpackerr, sqlite_backup, lxc_mount_masks), via --tags media with servarr_tags_override."
    }
  }
}
