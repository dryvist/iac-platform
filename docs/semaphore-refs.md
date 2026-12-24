# Which git ref a Semaphore run uses

Split out of [runbook.md](runbook.md), which is at its size limit.

## Which ref a run uses, and how to run a preview one

Semaphore binds a git ref to the **repository**, not to the run. A template
inherits whichever branch its repository names, and the task list afterwards
shows the commit it landed on but not the branch it came from. Nothing in the
product tags a template, and a template that silently overrode its repository's
branch would be worse — so the ref is made visible three times instead:

- **Repository name** — `ansible-proxmox-apps (main)` for the deployed ref,
  `ansible-proxmox-apps (develop)` for previews, plus `ansible-secrets-management
  (<release tag>)` for scheduled OpenBao rotation and `ansible-secrets-management
  (develop)` for the manual host secret-zero seed. One entry per ref; deployed
  apps runs use `main`, which advances only when a release is promoted. Other
  deployed refs are release tags that Renovate updates from upstream without
  release-age or weekend delays, then auto-merges after checks pass. Temporary
  exceptions are recorded beside the rules in `renovate.json`.
- **Template name** — the deployed ref keeps the bare name (`apps-site`); a
  preview ref is suffixed (`apps-site @ develop`).
- **View** — the tabs across the top of the template list. `Deployed` is
  position 0, so it is what opens by default; each preview ref gets its own tab
  behind it.

To run a preview ref, switch to its tab and start the suffixed template. To run
what is deployed, do nothing special — the default tab is the deployed one.

Two properties this preserves, both asserted at plan time rather than trusted:

- **Nothing scheduled ever runs an unreleased ref.** `schedules.tf` asserts on
  the `deployed` flag carried through from `repositories.tf`, not on the shape
  of a template name — a naming convention is not a control.
- **A run can only ever execute a pushed, reviewed commit.** SemaphoreUI accepts
  `ssh`, `http`, `file` and `git` URIs and bare absolute paths for a repository.
  Only remote HTTPS origins are permitted here, enforced by a variable
  validation and again by a precondition on the resolved set. A path- or
  file-scheme repository would run whatever happens to be on the plane's
  filesystem, which nothing reviews and nothing versions.

Adding a preview ref is one line: `preview_branches` on the repository in
`tofu/semaphore/variables.tf`. Its templates and its tab follow. Naming a branch
that does not exist upstream produces templates whose every run fails to clone,
so only name refs that are really there.

## Task duration

Every wrapped run has a rail, counted from the wrapper's first entry,
so the OpenBao env export and the collection install count against it. The rail
stops the collection install and the playbook run, each as a whole session, and
fails the task, so a stalled download frees its slot too. A stopped playbook
leaves no recap, and the wrapper treats a missing recap as a failure
([runbook.md](runbook.md)).
Semaphore's `max_task_duration_sec` is one server-wide value, the 3600-second
ceiling in `compose/docker-compose.yml`, so a single template cannot be given
more time through it. templates.tf turns an entry's rail into `--rail-sec=N` as
the first argument, the only position the wrapper honours:

- A template of a group repository gets `task_rail_default_sec`, 420 seconds.
- An entry whose slowest good real run plus 25 percent does not fit sets
  `rail_sec`, in whole minutes, with the measured time beside it. When a run is
  cut, find out why it got slower before changing the number.
  The most is 900; make a slower template faster.
- A template in `task_rail_unmeasured` has no good real run to measure. It, and
  every template of the three monoliths without `rail_sec`, keeps the wrapper's
  own 900 seconds.

Run times are the `start` and `end` of each task in the Semaphore API,
`/api/project/<id>/tasks`. Examples of entries with their own rail:

- `ai-site-promotion @ develop`, the develop-to-main promotion check, at 3600
  seconds and only from the develop ref (`only_branch`).
- `proxmox-site` and `apps-openbao-tagged` at 3600 seconds.
- `apps-openbao-rbac` and `apps-openbao-rbac @ develop` run only the
  `openbao_rbac` phase in the secrets project, limited to
  `openbao_group,localhost`, with the default 900-second rail. Pass
  `-e openbao_rbac_policy_name=<policy>` to select one policy; both are unscheduled.
- `apps-openbao-auth-methods` and `apps-openbao-auth-methods @ develop` run only
  the `openbao_auth_methods` phase in the secrets project, limited to
  `openbao_group,localhost`, with a 2700-second rail; both are unscheduled.
- `apps-openbao-install` and `apps-openbao-install @ develop` run only the
  `openbao_install` phase in the secrets project, limited to
  `openbao_group,localhost`, with the default 900-second rail. Pass
  `--limit <member>,localhost` to upgrade one store member; both are unscheduled.
- `apps-openbao-approle-config` and `apps-openbao-approle-config @ develop` run
  only the `openbao_approle_config` phase in the secrets project, limited to
  `openbao_group,localhost`, with the default 900-second rail. Pass
  `-e openbao_approle_config_name=<approle>` to select one AppRole; both are unscheduled.
- `apps-openbao-kv-seed` and `apps-openbao-kv-seed @ develop` run only the
  `openbao_kv_seed` phase (promoted and generated secret leaves,
  write-if-changed) in the secrets project, limited to
  `openbao_group,localhost`, with the default 900-second rail; both are unscheduled.
- `ai-llm-router` at 3600 seconds (the server ceiling); `apps-openbao-rotators`
  at 2400 seconds.
- `ai-hermes-agent` at 2400 seconds.
- `apps-upgrade` and its five wave siblings, `apps-upgrade-lxc-1` through
  `apps-upgrade-lxc-3`, `apps-upgrade-lxc-rest` and `apps-upgrade-vms`, at 3000
  seconds each.
- `proxmox-ssh-ca-trust` at 1800 seconds, the scheduled `ssh_ca_trust`-tagged run
  on the Proxmox nodes.

`tofu/semaphore/tests/promotion_rail_contract.tftest.hcl` pins that exact list.
A task override is appended after the template's arguments, so it cannot raise
the rail: a `--rail-sec` anywhere else fails the run before it starts.

## When a run is stopped at its limit

No template of a group repository runs longer than 15 minutes. The limit is there
so that a hung or slow run fails, frees its queue and gets looked at. Raising it
hides the fault and holds up every run behind it.

1. Read the run's output. It says that the run was stopped at its limit.
2. Compare the time stamps of the tasks with those of the last good run, and find
   the step that got slow or hung.
3. Fix that step. The host may be half converged, so run the template again.

Do not raise `rail_sec` or `task_rail_default_sec`, do not add the template to
`task_rail_unmeasured`, and do not edit the contract test to get the run through.
The contract test fails for any group template above 900 seconds, except the four
`proxmox-nodes-upgrade-` templates: stopping a node in the middle of its upgrade or
restart does more harm than waiting. If a run really
needs longer, split it into templates that each fit.

## Run one chunk by tags

A task override can add to a template's `--tags`, but it can't narrow them.
The template's own `--tags` come first, and Ansible merges every `--tags` it
gets into one set. So adding `--tags x` to a scoped template like
`apps-openhands` or `ai-hermes-agent` still runs everything that template pins.

To converge one chunk, use the repository's tags-only template
(`templates-catalog-tags.tf`): `ai-tags` for `ansible-proxmox-ai` or `apps-tags`
for `ansible-proxmox-apps`. Each pins `--tags tags_required`, a tag no role
task carries, so only the tags you name at launch run:

```sh
semaphore-run start --project <project> ai-tags -- --tags hermes_cron_doctor
semaphore-run start --project <project> apps-tags -- \
  --tags vikunja_webhook_status --limit vikunja_group,localhost
```

A launch that names no tags fails in the playbook's first play, before anything
converges. Every chunk must finish inside the default 900-second rail.

## Snapshot one guest before a risky change

`proxmox-guest-snapshot` runs `playbooks/guest-snapshot.yml` in ansible-proxmox
and takes (state `present`, the default) or removes (state `absent`) one named
snapshot of one guest, addressed by vmid. The play runs on the controller
against the Proxmox API; the template's argument list appends `localhost` to
its `proxmox` limit, as for every template. The
survey requires the vmid and the
snapshot name; the snapshot description and whether guest memory state is
included (`vmstate`, default false) are optional. Like the other guest actions
it is unscheduled and on demand, and the default 900-second rail applies.
