# ansible-proxmox-apps templates. See templates-catalog.tf for field docs.

locals {
  ansible_templates_apps = {
    apps-upgrade = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/upgrade.yml"
      limit            = "upgrade_wave_0"
      mutating         = true
      schedule_enabled = true
      extra_args       = []
      rail_sec         = 3000
      description      = "Weekly Debian guest OS upgrade, LXC wave 0; every Saturday, sibling waves in templates-catalog-apps-upgrade.tf."
    }

    apps-site = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "all"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Full application-layer converge."
    }

    apps-verify-grafana-dashboards = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/verify-grafana-dashboards.yml"
      limit            = "grafana_group"
      mutating         = false
      schedule_enabled = true
      extra_args       = []
      description      = "Read-only check that provisioned dashboards are loaded."
    }

    apps-validate-pipeline = {
      repository = "ansible-proxmox-apps"
      playbook   = "playbooks/validate-pipeline.yml"
      limit      = "all"
      # Composed of many imported validate-pipeline/* playbooks. Declared so it
      # can be run on demand, but marked mutating because "every imported play
      # is read-only" has not been established for all of them, and an unproven
      # read-only claim is not a basis for running something unattended.
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Log-pipeline validation across HAProxy, Cribl Edge and Cribl Stream."
    }

    # Two scoped second templates, never edits of apps-site: each narrows the
    # full-scope converge to one play-level tag on a static `include_role`, so
    # --tags reaches it cleanly (the constraint documented above).
    apps-zammad = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "zammad_group"
      tags             = "zammad"
      mutating         = true
      rail_sec         = 1800
      schedule_enabled = false
      extra_args       = []
      description      = "Zammad ITSM converge only (bootstrap seeds the incident closure-contract Job, SLA and overview), via --tags zammad."
    }

    # The 3600-second rail: the per-tier project access reconcile runs past 900 seconds.
    apps-vikunja = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "vikunja_group"
      tags             = "vikunja"
      mutating         = true
      rail_sec         = 3600
      schedule_enabled = false
      extra_args       = []
      description      = "Vikunja converge only, via --tags vikunja."
    }

    # The 3600-second rail: a full store reconciliation runs past 2400 seconds.
    apps-openbao-tagged = {
      repository       = "ansible-proxmox-apps"
      project          = "secrets"
      playbook         = "playbooks/site.yml"
      limit            = "all"
      tags             = "openbao"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 3600
      description      = "Store reconciliation only, via --tags openbao. Skips the baseline phase."
    }

    apps-openbao-rbac = {
      repository       = "ansible-proxmox-apps"
      project          = "secrets"
      playbook         = "playbooks/site.yml"
      limit            = "openbao_group"
      tags             = "openbao_rbac"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 2700
      extra_args       = []
      description      = "OpenBao RBAC policy phase only, via --tags openbao_rbac; pass -e openbao_rbac_policy_name to write one policy."
    }

    apps-openbao-auth-methods = {
      repository       = "ansible-proxmox-apps"
      project          = "secrets"
      playbook         = "playbooks/site.yml"
      limit            = "openbao_group"
      tags             = "openbao_auth_methods"
      mutating         = true
      schedule_enabled = false
      rail_sec         = 2700
      extra_args       = []
      description      = "OpenBao auth-method phase only (AppRole/JWT auth methods and Terrakube workspace JWT roles), via --tags openbao_auth_methods."
    }

    apps-openbao-approle-config = {
      repository       = "ansible-proxmox-apps"
      project          = "secrets"
      playbook         = "playbooks/site.yml"
      limit            = "openbao_group"
      tags             = "openbao_approle_config"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "OpenBao AppRole config phase only, via --tags openbao_approle_config; pass -e openbao_approle_config_name to reconcile one AppRole."
    }

    # Rotator and secret-age env files only, via --tags. The openbao role is
    # entered through an include_role that carries every phase tag, so the
    # inner tags select the tasks; the play-level tags stay on the same play.
    # These templates retain the repository's default project.
    # The 2400-second rail, as for apps-openbao-tagged.
    apps-openbao-rotators = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "openbao_group"
      tags             = "openbao_rotate,openbao_secret_age"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "On-box rotator and secret-age EnvironmentFile re-render only, via --tags openbao_rotate,openbao_secret_age."
    }

    # The log/telemetry pipeline hosts. The `cribl` tag covers all three plays
    # that make up the pipeline — Stream, Edge and the shared packs — each on a
    # static `roles:` list, so --tags reaches them under the constraint
    # documented above. The limit names both groups because the packs play
    # spans them.
    #
    # Declared because the full-scope template is the only other route to these
    # hosts and it measures ~98 minutes, which the converge budget forbids. A
    # scoped run reaches them in minutes.
    apps-cribl = {
      repository = "ansible-proxmox-apps"
      playbook   = "playbooks/site.yml"
      # COMMA, never a colon. A play's own `hosts:` accepts `a:b` as a union,
      # but --limit does not split on it: the whole string is taken as one
      # literal host name, matches nothing, and is dropped with a warning,
      # leaving only the appended localhost. The run then completes green over
      # a single host and changes nothing. Measured as task 205 — "Could not
      # match supplied host pattern, ignoring: cribl_edge:cribl_stream_group",
      # then a recap covering localhost alone. Single-group limits are fine,
      # which is why the grafana verifier's has always worked.
      limit            = "cribl_edge,cribl_stream_group"
      tags             = "cribl"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "Log/telemetry pipeline converge only (Stream, Edge, packs), via --tags cribl."
    }

    # The Stream half of apps-cribl on its own. Both halves together run past
    # the wrapper's 900-second default, which is why apps-cribl carries a
    # 2400-second rail. Run this entry, inside the default, when only the Stream
    # tier needs to move.
    apps-cribl-stream = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "cribl_stream_group"
      tags             = "cribl_stream"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "Pipeline Stream tier converge only, via --tags cribl_stream."
    }

    # The pack install play of apps-cribl on its own. That play carries the
    # cribl_packs tag on a static `roles:` list, so --tags reaches it; the Edge,
    # Stream and unpoller plays of apps-cribl do not. The limit names both
    # groups because the install play spans them.
    apps-cribl-packs = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "cribl_edge,cribl_stream_group"
      tags             = "cribl_packs"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 1800
      description      = "Cribl pack install only, via --tags cribl_packs."
    }

    # Grafana + VictoriaMetrics observability stack only. The full apps-site
    # converge takes far longer than a scoped run needs for this one stack;
    # this reaches grafana_group in minutes via the role's own play tag.
    apps-grafana = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "grafana_group"
      tags             = "grafana"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      rail_sec         = 2400
      description      = "Grafana/VictoriaMetrics stack converge only, via --tags grafana."
    }

    # Authelia SSO portal only. Same scoping rationale as apps-grafana: reaches
    # authelia_group in minutes via the role's own play tag instead of the
    # full apps-site converge.
    apps-authelia = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "authelia_group"
      tags             = "authelia"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "SSO gateway converge only, via --tags authelia."
    }

    # Prometheus-native network monitoring stack only. Same scoping rationale
    # as apps-grafana: reaches prometheus_group in minutes via the role's own
    # play tag instead of the full apps-site converge.
    apps-prometheus = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "prometheus_group"
      tags             = "prometheus"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Prometheus-native monitoring converge only, via --tags prometheus."
    }

    # Runner hosts only. Same argument as apps-cribl: the full-scope template is
    # the only other route to them, and it now exceeds the run budget before it
    # gets there, so those hosts are unreachable in practice.
    apps-github-runner = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "docker_vms"
      tags             = "github_runner"
      mutating         = true
      rail_sec         = 2400
      schedule_enabled = true
      extra_args       = []
      description      = "Runner host converge only, via --tags github_runner."
    }

    # Docker VM group only. Same argument as apps-github-runner: the
    # full-scope template is the only other route to the baseline plays
    # (ssh_ca_trust among them) and it now exceeds the run budget before it
    # gets there, so a VM that missed baseline once has no scoped path back
    # to it. `baseline` also carries ntp, node_exporter and cadvisor for this
    # host group — all lightweight (no apt installs beyond ntp's single
    # chrony package, everything else a binary/container fetch), so the set
    # stays well inside the run budget on three hosts.
    # Docker VM group only. `baseline` also carries ntp, node_exporter and
    # cadvisor for this host group. See templates-catalog-apps-site-split.tf
    # for the apt_proxy/registry_mirror split of this same play by host group.
    apps-baseline-docker-vms = {
      repository       = "ansible-proxmox-apps"
      playbook         = "playbooks/site.yml"
      limit            = "docker_vms"
      tags             = "baseline"
      mutating         = true
      schedule_enabled = false
      extra_args       = []
      description      = "Docker VM baseline converge only (ssh_ca_trust, ntp, node_exporter, cadvisor), via --tags baseline."
    }
  }
}
