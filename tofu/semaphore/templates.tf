# One template per playbook Semaphore may run.
#
# Every Ansible template is a `bash` template invoking the recap wrapper, never
# `ansible-playbook` and never run-ansible.sh directly:
#
#   semaphore-run-ansible.sh ./scripts/run-ansible.sh <playbook> --limit <hosts>[,localhost] --diff
#
# The wrapper is baked into the image at /usr/local/bin by
# compose/semaphore/Dockerfile, so it is named without a path: `bash <name>`
# resolves a slash-free script through PATH, while a path would be interpreted
# relative to the checked-out Ansible repository, which does not carry it.
#
# Three constraints, each of which has already cost this estate a bad run:
#
#   * `--limit` must include `localhost`. The tofu inventory is loaded by a play
#     inside the playbook, so a limit that excludes localhost skips that play
#     and the whole run no-ops at exit 0.
#   * `--diff`, never `--check`. A dry run is not a converge and must not be
#     able to masquerade as one.
#   * the wrapper applies the PLAY RECAP as the verdict instead of trusting the
#     wrapped exit code, because run-ansible.sh can exit 0 on a run interrupted
#     mid-play. Calling run-ansible.sh bare loses that.
#
# Declarative-drift audit (semaphoreui_project_template): settable attributes are
# name, project_id, repository_id, inventory_id, environment_id, app, playbook,
# arguments, description, git_branch, view_id, allow_override_args_in_task,
# suppress_success_alerts, and the build / deploy / survey_vars / task_params /
# vaults blocks. Declared below: the identity and wiring fields, app, playbook,
# arguments, description, allow_override_args_in_task, suppress_success_alerts,
# survey_vars and view_id. Deliberately absent: git_branch (the
# repository's own branch governs — an override here would silently run a
# different ref than the one declared in repositories.tf; running a second ref
# is expressed instead by a second repository entry, which puts the ref in the
# repository name, the template name and the view), build and deploy (artifact
# templates, unused), task_params and vaults. survey_vars is optional and is
# declared only on a template that needs a typed run-time selection.

# The catalog itself (local.ansible_templates) lives in templates-catalog.tf.

# Cross the playbooks with the refs their repository may be run from.
#
# The deployed ref keeps the bare template key, so its resource address, its
# name in the UI and every schedule that reaches it are all unchanged — this
# adds templates, it does not renumber the existing ones. `project_id` is
# ForceNew, though: a template whose project is not `apps` (the original single
# project, project.tf) is recreated with a new numeric id on the apply that
# introduces the split. A preview ref gets
# `<template> @ <branch>`, which is what the run history will show.
#
# `deployed` rides along because schedules.tf must be able to assert that
# nothing unattended reaches a preview ref, and asserting on a substring of the
# key would be a naming convention pretending to be a control.
#
# A template marked `deployed_only` gets no preview variant at all: removing
# the flag is the only way to bring one back, so it cannot reappear by adding a
# preview branch to the repository.
locals {
  ansible_template_refs = {
    for pair in flatten([
      for tname, t in local.ansible_templates : [
        for rkey, r in local.project_repository_refs : {
          key = r.deployed ? tname : "${tname} @ ${r.branch}"
          value = merge(t, {
            project        = r.project
            repository_key = rkey
            branch         = r.branch
            deployed       = r.deployed
            template       = tname
            rail_sec       = local.task_rail[tname]
          })
        } if r.project == try(t.project, local.repository_projects[t.repository]) && r.repo == t.repository && (r.deployed || !try(t.deployed_only, false)) && try(t.only_branch, r.branch) == r.branch
      ]
    ]) : pair.key => pair.value
  }
}

# The wrapper appends localhost to host limits. A local-only limit already
# names it and stays single; an empty limit would drop the real hosts entirely.
resource "terraform_data" "limit_guard" {
  lifecycle {
    precondition {
      condition = alltrue([
        for k, t in local.ansible_templates :
        length(trimspace(t.limit)) > 0 && (!strcontains(t.limit, "localhost") || t.limit == "localhost")
      ])
      error_message = "Every ansible_templates entry needs a non-empty host limit without localhost, except for the local-only limit \"localhost\"."
    }
    # `secrets`: openbao*-tagged apps runs only.
    precondition {
      condition = alltrue([
        for t in local.ansible_templates : try(t.project, local.repository_projects[t.repository]) != "secrets" || (
          t.repository == "ansible-proxmox-apps" && alltrue([for tag in split(",", try(t.tags, "")) : can(regex("^openbao(_|$)", tag))])
        )
      ])
      error_message = "Only openbao*-tagged ansible-proxmox-apps templates may name project = \"secrets\"."
    }
    # An only_branch that is no preview ref of its repository builds no template.
    precondition {
      condition = alltrue([
        for t in local.ansible_templates : try(t.only_branch, null) == null || contains(
          try(var.ansible_repositories[t.repository].preview_branches, []), t.only_branch
        )
      ])
      error_message = "A template's only_branch must name one of its repository's preview_branches, or it is built from no ref at all."
    }
  }
}

resource "semaphoreui_project_template" "ansible" {
  for_each = local.ansible_template_refs

  project_id     = semaphoreui_project.each[each.value.project].id
  repository_id  = semaphoreui_project_repository.ansible[each.value.repository_key].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu[each.value.project].id
  environment_id = semaphoreui_project_environment.homelab[each.value.project].id

  # Deployed templates sit on the first tab; a preview ref gets its own, so
  # picking one is a deliberate act rather than a misread of a list.
  view_id = semaphoreui_project_view.each["${each.value.project}/${each.value.deployed ? "deployed" : each.value.branch}"].id

  name = each.key
  description = each.value.deployed ? each.value.description : join(" ", [
    each.value.description,
    "Runs the ${each.value.branch} ref — unreleased, on demand only, never scheduled.",
  ])

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  # The rail allowance is the first argument or it is nothing: the wrapper reads
  # --rail-sec only from there (scripts/semaphore-run-ansible.sh).
  arguments = concat(
    try(each.value.rail_sec, null) != null ? ["--rail-sec=${each.value.rail_sec}"] : [],
    try(each.value.runner, ["./scripts/run-ansible.sh"]),
    [each.value.playbook],
    try(each.value.tags, null) != null ? ["--tags", each.value.tags] : [],
    ["--limit", each.value.limit == "localhost" ? "localhost" : "${each.value.limit},localhost"],
    try(each.value.diff, true) ? ["--diff"] : [],
    try(each.value.extra_args, []),
  )

  survey_vars = try(each.value.survey_vars, null)

  # UI/API task arguments append after template arguments (services/tasks
  # getShellArgs, v2.19.14). This is the provider's only per-task override:
  # limit/tags are arguments, not separate controls (SemaphoreUI Provider,
  # resource/project_template.md; Context7 /semaphoreui/semaphore-terraform-provider).
  # After a budget-gate stop, callers can rerun failed hosts with --limit and
  # remaining stages with --tags. limit_guard checks declared limits at plan
  # time, not launch-time overrides; callers must retain --limit ...,localhost
  # and --diff. Catalog-based application scopes opt out so a task cannot
  # replace or append another scope.
  allow_override_args_in_task = try(each.value.allow_override_args_in_task, true)

  # Every project alerts on failure (project.tf); no template posts success.
  suppress_success_alerts = true

  lifecycle {
    precondition {
      condition     = coalesce(each.value.rail_sec, 900) <= local.task_rail_max_sec[each.value.template]
      error_message = "Over 15 minutes. Do not raise the limit: fix the slow step (docs/semaphore-refs.md)."
    }
  }
}

# The Nautobot parity report: a localhost-only playbook that resolves the
# published inventory artifact, reads the read-only Nautobot credential from
# the store for the duration of the play, and runs the comparison script. By
# that script's own contract it exits non-zero only on an API error, never on
# drift, which is what makes it safe to schedule — see schedules.tf. It runs
# through the same wrapper as every other template, so the run environment
# carries nothing for it. Declared apart from ansible_templates because it has
# no host pattern: the play names localhost itself.
#
# It is bound to the Nautobot inventory rather than the tofu one so that the
# scheduled job exercises the same resolution path a future cutover would use.
resource "semaphoreui_project_template" "nautobot_drift" {
  project_id     = semaphoreui_project.each["apps"].id
  repository_id  = semaphoreui_project_repository.ansible["apps/ansible-proxmox-apps"].id
  inventory_id   = semaphoreui_project_inventory.homelab_nautobot.id
  environment_id = semaphoreui_project_environment.homelab["apps"].id

  # Deployed ref only: this one is scheduled, and nothing scheduled runs an
  # unreleased ref.
  view_id = semaphoreui_project_view.each["apps/deployed"].id

  name        = "nautobot-drift-report"
  description = "Read-only report comparing Nautobot against the published inventory."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/nautobot-drift.yml",
    "--limit", "localhost",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = true
}

# Every 12h: rotate openbao_secrets domain AppRole secret_ids. Declared
# apart from ansible_templates: no host pattern, the play names localhost
# itself.
# Auth: the scheduled AppRole pair from the platform env document the
# wrapper exports.
resource "semaphoreui_project_template" "openbao_rotate_scheduled" {
  project_id     = semaphoreui_project.each["secrets"].id
  repository_id  = semaphoreui_project_repository.ansible["secrets/ansible-secrets-management"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["secrets"].id
  environment_id = semaphoreui_project_environment.homelab["secrets"].id

  # Deployed ref only: this one is scheduled, and nothing scheduled runs an
  # unreleased ref.
  view_id = semaphoreui_project_view.each["secrets/deployed"].id

  name        = "openbao-rotate-approles-scheduled"
  description = "Scheduled rotation of openbao_secrets domain AppRole secret_ids."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/openbao-rotate-approles.yml",
    "-i", "localhost,",
    "--limit", "localhost", "--diff",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = true
}

# One-shot seed of host secret-zero identities into the env document.
# Manual only: no schedule reaches it. Same auth as the scheduled rotation.
resource "semaphoreui_project_template" "openbao_seed_host_secret_zero" {
  project_id     = semaphoreui_project.each["secrets"].id
  repository_id  = semaphoreui_project_repository.ansible["secrets/ansible-secrets-management@develop"].id
  inventory_id   = semaphoreui_project_inventory.homelab_tofu["secrets"].id
  environment_id = semaphoreui_project_environment.homelab["secrets"].id
  view_id        = semaphoreui_project_view.each["secrets/develop"].id

  name        = "openbao-seed-host-secret-zero @ develop"
  description = "Seeds host secret-zero AppRole pairs into the env document; skips any already present. Runs the develop ref, on demand only."

  app      = "bash"
  playbook = "semaphore-run-ansible.sh"
  arguments = [
    "./scripts/run-ansible.sh", "playbooks/openbao-seed-host-secret-zero.yml",
    "-i", "localhost,",
    "--limit", "localhost", "--diff",
  ]

  allow_override_args_in_task = false
  suppress_success_alerts     = true
}
