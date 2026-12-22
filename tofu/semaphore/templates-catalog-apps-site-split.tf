# Further ansible-proxmox-apps site.yml splits, kept in their own file
# because templates-catalog-apps.tf hit the 12KB File Size gate. See
# templates-catalog-apps.tf for field docs and the pattern these follow
# (apps-cribl/apps-cribl-stream, apps-grafana, apps-zammad, ...).
#
# Covers the plays that had no --tags entry point yet (Vikunja 3476): 01's
# apt-proxy/apt-cacher/Zot/syslog-forwarder/RustFS/PBS, 02's DNS/HAProxy/
# netmon/exporters, 03 in full, 04's remaining collab apps, and 05's media
# stack. Each template reuses the role's own existing per-play tags — no
# ansible-proxmox-apps role changes.

locals {
  ansible_templates_apps_site_split = {
    # The LXC-side half of site/01-baseline-infra.yml's "Configure apt proxy
    # on LXC containers and docker VMs" play (measured 6m20s combined across
    # both host groups — the single biggest chunk in task 328's profile).
    # Splitting the play by host group between this template and
    # apps-docker-apt-proxy below keeps each half under budget without
    # touching ansible.cfg/strategy. Also picks up the other single-group
    # LXC plays in 01 that have no template of their own.
    apps-baseline-lxc = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "lxc_containers,apt_cacher_group,registry_group,object_storage_group,pbs_group"
      tags             = "baseline,apt_proxy,apt_cacher_ng,package_caches,zot,syslog_forwarder,object-storage,pbs"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "LXC-side baseline converge (apt cache/proxy, phase-1 package caches, Zot, syslog forwarder, RustFS, PBS, ssh_ca_trust/ntp/node_exporter/cadvisor on LXCs), via --tags baseline,apt_proxy,apt_cacher_ng,package_caches,zot,syslog_forwarder,object-storage,pbs."
    }

    apps-log-policy = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "managed_linux_guests"
      tags             = "log_policy"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Converges journald and logrotate policy on managed Linux guests only."
    }

    # site/01-baseline-infra.yml's node_exporter play alone, on every guest.
    apps-node-exporter = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "all"
      tags             = "node_exporter"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Guest node_exporter converge only (LXC + VM), via --tags node_exporter."
    }

    # The docker_vms-side half of the same apt-proxy play, plus 01a's Docker
    # registry mirror play (also lxc_containers:docker_vms). apps-baseline-
    # docker-vms (templates-catalog-apps.tf) already covers docker_vms's
    # baseline tag (ssh_ca_trust/ntp/node_exporter/cadvisor); this covers the
    # rest of that host group's baseline-phase work.
    apps-docker-apt-proxy = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "docker_vms"
      tags             = "apt_proxy,registry_mirror"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Docker VM apt proxy and registry mirror converge only, via --tags apt_proxy,registry_mirror."
    }

    # site/02-dns-and-pipeline.yml, minus cribl/cribl_stream/prometheus which
    # already have their own scoped templates in templates-catalog-apps.tf.
    apps-dns-pipeline = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "technitium_dns_group,haproxy_group,netmon_group,prometheus_group,unifi_metrics_group"
      tags             = "technitium_install,technitium_dns,haproxy,netmon,smokeping,prometheus_pve_exporter,github_exporter,unifi_metrics"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "DNS and syslog/netflow pipeline converge (Technitium, HAProxy, netmon, exporters), via --tags technitium_install,technitium_dns,haproxy,netmon,smokeping,prometheus_pve_exporter,github_exporter,unifi_metrics."
    }

    # site/03-notifications-and-core-apps.yml in full — no play in this file
    # has its own template yet.
    apps-core-apps = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "mailpit_group,ntfy_group,healthchecks_group,technitium_dns_group,traefik_group,haproxy_group,openbao_group,docker_vms,mssql_group,postgres_group,postgres_ai_group,nautobot_group,idrac_kvm_group,n8n_group"
      tags             = "mailpit,ntfy,healthchecks,service_deadman,mssql_docker,postgres,postgres_ai,nautobot,agent_sandbox,opentofu_cli,idrac_kvm_docker,n8n_docker"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Notifications and core apps converge (mailpit, ntfy, healthchecks, deadman, mssql, postgres, nautobot, n8n, ...), via --tags mailpit,ntfy,healthchecks,service_deadman,mssql_docker,postgres,postgres_ai,nautobot,agent_sandbox,opentofu_cli,idrac_kvm_docker,n8n_docker."
    }

    # Phase 4 of the postgres role (managed roles, databases, pg_hba) plus the
    # nautobot play, on the apps database guest and the nautobot guest only.
    # Task arguments are appended to a template's own, and --tags accumulates
    # as a union, so apps-core-apps cannot be narrowed at launch: this entry
    # carries the narrow tag itself. A launch passes the installed PostgreSQL
    # major as a task argument (-e postgres_cluster_version=<major>) because
    # the narrow run skips the role's version discovery.
    apps-postgres-roles = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "postgres-apps,nautobot"
      tags             = "postgres_roles,nautobot"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Managed PostgreSQL roles and the nautobot play on their two guests only, via --tags postgres_roles,nautobot."
    }

    # Dedicated narrow task: the play, block, and dynamic role include carry
    # this tag, and only the credential import inside the role is tagged.
    apps-agent-sandbox-credentials = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "agent_sandbox_host"
      tags             = "agent_sandbox_credentials"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      description      = "Agent sandbox credential refresh only, via --tags agent_sandbox_credentials."
    }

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

    apps-agent-sandbox = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "agent_sandbox_host"
      tags             = "agent_sandbox"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Agent sandbox host converge only, via --tags agent_sandbox."
    }

    # site/04-secrets-and-collab-apps.yml, minus openbao (apps-openbao-tagged),
    # zammad, vikunja, authelia and grafana, which already have their own
    # scoped templates in templates-catalog-apps.tf.
    apps-collab = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "immich_group,homeassistant_group,phpipam_group,homarr_group,homepage_group,glance_group,status_group,traefik_group"
      tags             = "immich,homeassistant,phpipam,homarr,homepage,glance,status,traefik"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Remaining collaboration apps converge (immich, homeassistant, phpipam, homarr, homepage, glance, status, traefik), via --tags immich,homeassistant,phpipam,homarr,homepage,glance,status,traefik."
    }

    # site/05-media-and-gate.yml. site/04b-github-runners.yml's own play is
    # already covered by apps-github-runner (templates-catalog-apps.tf), so
    # only the `media` tag is needed here.
    apps-media = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "media_group"
      tags             = "media"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Media stack converge only, via --tags media."
    }

    # site/04's Traefik ingress play alone. apps-collab also carries it, but
    # runs it last, after every collab app.
    apps-traefik = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "traefik_group"
      tags             = "traefik"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Traefik ingress converge only, via --tags traefik."
    }

    # site/04c-wall.yml: the server-room wall pages and data gateway.
    apps-wall = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "wall_group"
      tags             = "wall"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Server-room wall converge only, via --tags wall."
    }

    apps-status = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "status_group"
      tags             = "status"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Status stack (Gatus + Uptime Kuma) converge only, via --tags status."
    }

    # The postgres role's never-tagged dr_restore and db_connection_report
    # tasks, each gated by its own input: a launch fills in only the survey
    # fields for the task it wants and the other stays inert. The play carries
    # the postgres tags, so --tags reaches the static role tasks. The drill
    # restores the newest on-host dump of the source database into the scratch
    # database, compares row counts, and drops the scratch database.
    apps-postgres-dr-drill = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "postgres_group"
      tags             = "dr_restore,db_connection_report"
      mutating         = true
      schedule_enabled = false
      extra_args       = ["-e", "postgres_dr_restore_drop_after=true"]
      survey_vars = [
        {
          name        = "postgres_dr_restore_source_db"
          title       = "Source database"
          description = "Database whose newest on-host dump is restored. Empty skips the drill."
          required    = false
          type        = "string"
        },
        {
          name        = "postgres_dr_restore_db"
          title       = "Scratch database"
          description = "Scratch database to restore into and then drop. Must not be a managed database."
          required    = false
          type        = "string"
        },
        {
          name        = "postgres_connection_report_db"
          title       = "Report database"
          description = "Database whose connected client addresses are listed. Empty skips the report."
          required    = false
          type        = "string"
        },
      ]
      description = "Restore drill of a database's newest on-host dump into a scratch database, and a read-only connection report, via --tags dr_restore,db_connection_report."
    }
  }
}
