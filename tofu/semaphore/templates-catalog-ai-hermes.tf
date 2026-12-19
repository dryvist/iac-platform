# The Hermes Agent entries, kept in their own file because
# templates-catalog-ai.tf is at the 12KB File Size gate. Entries here follow
# the field docs in templates-catalog.tf and the shape of the sibling entries
# in templates-catalog-ai.tf.

locals {
  ansible_templates_ai_hermes = {
    # diff = false: the role syncs a full source tree, and its --diff output
    # is too large to store as task output. The 3600-second rail, the server
    # ceiling: a converge of one Hermes host with its cron drain runs past 2400.
    # Every limit in this file leaves out the converge-manual-only guests.
    ai-hermes-agent = {
      repository  = "ansible-proxmox-ai"
      playbook    = "playbooks/site.yml"
      limit       = "hermes_agent_group:!converge_manual_only_group"
      tags        = "hermes_agent"
      mutating    = true
      diff        = false
      rail_sec    = 3600
      description = "Hermes Agent (and companion identities) converge only, scoped by tag and limit."
    }

    # The weekly upgrade applies merged Hermes and prompt-pack pins one wave per
    # run, so each run fits the rail. The last wave takes every Hermes host
    # outside waves 1 to 3, so a new host is covered without an edit here. No
    # wave reaches a converge-manual-only guest. The 600-second drain keeps a
    # restart inside the rail.
    ai-hermes-agent-wave-1 = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "converge_wave_1_group:!converge_manual_only_group"
      tags             = "hermes_agent"
      mutating         = true
      schedule_enabled = true
      deployed_only    = true
      diff             = false
      rail_sec         = 3600
      extra_args       = ["-e", "hermes_agent_cron_drain_timeout_seconds=600"]
      description      = "Weekly Hermes Agent converge, wave 1 only (converge_wave_1_group)."
    }

    ai-hermes-agent-wave-2 = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "converge_wave_2_group:!converge_manual_only_group"
      tags             = "hermes_agent"
      mutating         = true
      schedule_enabled = true
      deployed_only    = true
      diff             = false
      rail_sec         = 3600
      extra_args       = ["-e", "hermes_agent_cron_drain_timeout_seconds=600"]
      description      = "Weekly Hermes Agent converge, wave 2 only (converge_wave_2_group)."
    }

    ai-hermes-agent-wave-3 = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "converge_wave_3_group:!converge_manual_only_group"
      tags             = "hermes_agent"
      mutating         = true
      schedule_enabled = true
      deployed_only    = true
      diff             = false
      rail_sec         = 3600
      extra_args       = ["-e", "hermes_agent_cron_drain_timeout_seconds=600"]
      description      = "Weekly Hermes Agent converge, wave 3 only (converge_wave_3_group)."
    }

    ai-hermes-agent-wave-rest = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "hermes_agent_group:!converge_wave_1_group:!converge_wave_2_group:!converge_wave_3_group:!converge_manual_only_group"
      tags             = "hermes_agent"
      mutating         = true
      schedule_enabled = true
      deployed_only    = true
      diff             = false
      rail_sec         = 3600
      extra_args       = ["-e", "hermes_agent_cron_drain_timeout_seconds=600"]
      description      = "Weekly Hermes Agent converge, every host outside waves 1 to 3."
    }

    # Ansible unions repeated --tags, so the hermes_crons component cannot be
    # selected by adding a tag to ai-hermes-agent: it needs its own template.
    # diff = false for the same reason as ai-hermes-agent. The rail is a
    # temporary exception to the 10-minute component rule: the direct-cron
    # reconcile includes its per-job task file once per job, about 8 s each, so
    # a full fleet run takes about 15 minutes. Return to 540 once the reconcile
    # handles every job in one pass.
    ai-hermes-crons = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "hermes_agent_group:!converge_manual_only_group"
      tags             = "hermes_crons"
      mutating         = true
      schedule_enabled = false
      diff             = false
      rail_sec         = 1200
      description      = "Hermes cron reconcile only: prompt catalog, pre-reconcile checks and the cron fleet."
    }

    # The runtime component, on the role's own static component tags: operators
    # converge runtime changes as a task of their own, so the task stays short
    # and never drags configuration, content or crons along. Like ai-hermes-crons
    # it is a second template, never an edit to ai-hermes-agent.
    ai-hermes-runtime = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "hermes_agent_group:!converge_manual_only_group"
      tags             = "hermes_runtime_install,hermes_patches,hermes_units_gateways"
      mutating         = true
      schedule_enabled = false
      diff             = false
      description      = "Hermes Agent runtime only: pinned install, source patches and gateway units."
    }

    # The configuration component, on the same role tags: operators converge
    # profiles, content and logging as a task of their own, so the task stays
    # short and never touches the runtime. Same second-template rule. A run
    # takes a little over 30 minutes, past the wrapper's 900-second default, so the
    # rail is 3600 seconds.
    ai-hermes-config = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "hermes_agent_group:!converge_manual_only_group"
      tags             = "hermes_profiles_env,hermes_content_scripts,hermes_agent_logging"
      mutating         = true
      schedule_enabled = false
      diff             = false
      rail_sec         = 3600
      description      = "Hermes Agent configuration only: profiles and environment, content scripts and logging."
    }
  }
}
