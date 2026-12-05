# The Hermes Agent entries, kept in their own file because
# templates-catalog-ai.tf is at the 12KB File Size gate. Entries here follow
# the field docs in templates-catalog.tf and the shape of the sibling entries
# in templates-catalog-ai.tf.

locals {
  ansible_templates_ai_hermes = {
    # diff = false: the role syncs a full source tree, and its --diff output
    # is too large to store as task output. The 2400-second rail: a full converge
    # of the Hermes identities runs past the 900-second default.
    # The weekly schedule applies merged Hermes and prompt-pack pins to every
    # host without a manual run; a manual run picks hosts by appending
    # --limit <host>,localhost. Starting at :13 places the restart handler at
    # :28-:43 and lets the 600-second drain finish by :53, inside the rail.
    # Guests tagged converge-manual-only are left out; a manual run that names
    # the host with --limit still reaches them.
    ai-hermes-agent = {
      repository       = "ansible-proxmox-ai"
      playbook         = "playbooks/site.yml"
      limit            = "hermes_agent_group:!converge_manual_only_group"
      tags             = "hermes_agent"
      mutating         = true
      diff             = false
      rail_sec         = 2400
      schedule_enabled = true
      extra_args       = ["-e", "hermes_agent_cron_drain_timeout_seconds=600"]
      description      = "Hermes Agent (and companion identities) converge only, scoped by tag and limit."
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
      limit            = "hermes_agent_group"
      tags             = "hermes_crons"
      mutating         = true
      schedule_enabled = false
      diff             = false
      rail_sec         = 1200
      description      = "Hermes cron reconcile only: prompt catalog, pre-reconcile checks and the cron fleet."
    }
  }
}
