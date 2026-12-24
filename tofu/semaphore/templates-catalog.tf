# The playbook catalog: one entry per playbook Semaphore may run.
# templates.tf turns these into resources; the header there explains the
# wrapper contract every entry rides on.
#
# Split by repository (templates-catalog-<repo>.tf) to stay under the 12 KB
# file-size gate — this file only merges the per-repository maps into the one
# `ansible_templates` map templates.tf consumes. Field documentation:
#
#   `limit` is the host pattern WITHOUT localhost; the argument list appends
#   it, so no entry here can forget it.
#
#   `mutating` drives schedules.tf. It is not a comment — a template marked
#   false is eligible to run unattended, so it is the safety property of this
#   whole file and is asserted on below.
#
#   `tags` is optional and omitted by almost every entry. Set it only when a
#   playbook must be run for some of its plays rather than in full, and only
#   after confirming each tag is carried by the play and every dynamic
#   `include_role` on its path — `--tags` never reaches inside an untagged
#   include, and a tag that matches nothing yields a converge that runs cleanly,
#   changes nothing and reports success. A scoped entry still names the ENTRY
#   playbook (the one whose preamble loads the inventory), never an imported
#   fragment of it. A scoped entry is a second template, never an edit to the
#   full-scope one, so narrowing this file can never narrow what an existing
#   caller already gets.
#
#   `deployed_only` is optional. Set it on a template that must exist only
#   for the repository's deployed ref: templates.tf then builds no
#   `@ <branch>` preview variant of it, whatever preview branches the
#   repository declares.
#
#   `only_branch` is optional. Set it to one ref to build the entry from that
#   ref alone: templates.tf then builds no variant from any other ref, the
#   deployed one included. It must name one of the repository's
#   preview_branches, checked in templates.tf.
#
#   `rail_sec` is optional. Set it to a number of seconds only when the
#   entry's measured run time does not fit task_rail_default_sec (task-rail.tf),
#   and write that time beside it, 900 at the most. Never raise it to get a
#   stopped run through: find the slow step and make it faster. templates.tf puts the rail first in the
#   arguments, where the wrapper alone honours it. The contract test in tests/
#   lists every entry allowed to set it, with its value, and caps each value
#   at the server ceiling.
#
#   `project` is optional. Left out, the entry lands in its repository's
#   project (project.tf repository_projects). Only openbao-tagged
#   ansible-proxmox-apps entries set it, to "secrets" — templates.tf asserts it.
#
#   `diff` is optional and defaults to true, which appends `--diff`. Set it to
#   false only on an entry whose diffs are too large to store as task output,
#   such as a role that syncs a whole source tree. Never replace it with
#   `--check`.

locals {
  ansible_templates = merge(
    local.ansible_templates_apps,
    local.ansible_templates_apps_upgrade,
    local.ansible_templates_apps_site_split,
    local.ansible_templates_apps_media,
    local.ansible_templates_apps_rotate,
    local.ansible_templates_apps_nautobot,
    local.ansible_templates_apps_openbao_kv_seed,
    local.ansible_templates_apps_openbao_auth_methods,
    local.ansible_templates_apps_openbao_install,
    local.ansible_templates_apps_openhands,
    local.ansible_templates_apps_runner_audit,
    local.ansible_templates_apps_hatchet,
    local.ansible_templates_apps_workstation_recovery,
    local.ansible_templates_proxmox,
    local.ansible_templates_proxmox_guests,
    local.ansible_templates_proxmox_ssh_ca,
    local.ansible_templates_proxmox_timers,
    local.ansible_templates_proxmox_facts,
    local.ansible_templates_proxmox_nodes,
    local.ansible_templates_splunk,
    local.ansible_templates_ai,
    local.ansible_templates_ai_hermes,
    local.ansible_templates_ai_scheduled,
    local.ansible_templates_ai_trial,
    local.ansible_templates_ai_benchmark,
    local.ansible_templates_saturday_deploys,
    local.ansible_templates_tags,
    local.ansible_templates_smarthome,
    local.ansible_templates_homelab_apps,
    local.ansible_templates_networking,
    local.ansible_templates_observability,
    local.ansible_templates_security,
    local.ansible_templates_productivity,
    local.ansible_templates_cicd,
    local.ansible_templates_agents,
    local.ansible_templates_automation,
    local.ansible_templates_database,
    local.ansible_templates_hermes,
    local.ansible_templates_llm,
    local.ansible_templates_storage,
  )
}
