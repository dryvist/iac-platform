# Runbook

## Availability

The platform VM's node now runs 24/7 — its former nightly
power-off (~22:00) was removed (ansible-proxmox#354). Notes that still apply:

- **State is off-node.** State objects live in RustFS on a different node,
  independent of the platform VM. A run killed mid-flight leaves the workspace
  lock held — see "Stuck workspace lock" below.
- **No CI plan/apply**: plan/apply run from a local CLI or the UI, never CI —
  this is the security model, not a power constraint. Static repository checks
  remain independent.
- Backup jobs: vzdump for the VM; the in-stack pg_dump sidecar runs ~12:00.

## Hung single service (e.g. executor)

`deploy.sh --restart <service>` force-recreates only that compose service
(`up -d --force-recreate --no-deps`) with the same OpenBao environment as a
full deploy. A job the API still reports `running` afterwards must be
cancelled explicitly; the restart does not update job state.

## Stuck workspace lock (run killed mid-flight)

Terrakube holds locks in its own DB (not in RustFS). After an ungraceful stop:
UI → organization → workspace → release the lock (or via API with a PAT).
Then re-run the plan; remote runs are idempotent up to the apply boundary.

## RustFS compatibility (top MVP risk)

Terrakube's Java AWS SDK talks to RustFS through `https://s3.<domain>`
(path-style). If state writes fail with checksum/XML errors after an image
bump, suspect SDK flexible-checksums vs RustFS. Contained fallback: re-add the
upstream reference's bundled minio service to the compose file temporarily and
point `TK_OUTPUT_ENDPOINT` at it while investigating.

## Backups / restore

Precious state = postgres volume (Terrakube org/workspace/lock DB + Semaphore)
and the RustFS `terrakube` bucket (tfstate/outputs). Layers:

1. `postgres-backup` sidecar: daily gzipped `pg_dumpall` ~12:00 into
   `/var/lib/platform/backups` on the VM disk (keeps 14).
2. vzdump of the whole VM (schedule inside the node's on-window).
3. The RustFS LXC is on another node under the existing snapshot/replication layers.
4. Everything else is rebuildable from **git + the age key alone**:
   `deploy.sh` is deliberately imperative and never depends on Terrakube.

Restore drill: restore VM from vzdump → stack auto-starts → if postgres is
inconsistent, `gunzip -c pg_dumpall-<date>.sql.gz | psql` → workspaces re-apply from
`tofu/terrakube` on local state if needed.

## Secret rotation

- Everything in OpenBao `secret/platform/terrakube/main` rotates via a KV write
  - redeploy.
- **PAT_SECRET / INTERNAL_SECRET rotation invalidates every issued Terrakube
  token** (user PATs) — plan for re-login on every machine.

## Executor pool and provider cache

`TK_EXECUTOR_REPLICAS` sets the static Terrakube executor pool size (default 3).
The API keeps one Compose service URL for dispatch, and Terrakube 2.33+ limits
each replica to one active job while retrying a busy executor. Terrakube still
serializes runs per workspace, so the pool allows up to three independent
workspaces to run at once. The pool uses Compose service discovery rather than
container names or published executor ports. Terrakube's [ephemeral executor
mode](https://docs.terrakube.io/getting-started/deployment/ephemeral-agents)
creates Kubernetes Jobs and requires Kubernetes service-account and RBAC
configuration, so it does not apply to this Compose stack.

Providers persist in the `executor_plugin_cache` volume (`TF_PLUGIN_CACHE_DIR`).
OpenTofu 1.10 and later use filesystem locking for concurrent access to the
global provider cache, so concurrent `tofu init` operations can share this
volume on a filesystem that supports locks ([OpenTofu release notes](https://opentofu.org/docs/v1.10/intro/whats-new/#global-provider-cache-lock)).
`terrakube-executor-cache-init` sets its owner on a full `deploy.sh` (not
`--restart`). `TF_REGISTRY_CLIENT_TIMEOUT`, `TF_REGISTRY_DISCOVERY_RETRY` and
`TF_PROVIDER_DOWNLOAD_RETRY` retry through brief WAN loss.

## Upgrades

Renovate tracks pin defaults in `compose/.env.example`. `deploy.sh` loads
it before site values and overrides in gitignored `compose/.env`. Smoke-test
after bumps; take `pg_dumpall` before major-version bumps.

## Semaphore SSO

Semaphore keeps its own local admin (`SEMAPHORE_ADMIN` / `SEMAPHORE_ADMIN_PASSWORD`)
as break-glass and additionally offers "Sign in with Authelia" via
`SEMAPHORE_OIDC_PROVIDERS` (compose/docker-compose.yml), sourced from an OIDC
client registered in Authelia (client id `semaphore`, redirect
`https://semaphore.<domain>/api/auth/oidc/authelia/redirect`). Dex gains the
same second login path for Terrakube itself (compose/dex/config.yaml, connector
id `authelia`) — see the caveat comment on that connector: an Authelia login to
Terrakube authenticates but does not currently carry the org-qualified group
the GitHub connector does, so it will not grant Terrakube admin rights until
Authelia's group claim is reshaped to match.

**Verify SSO end to end:**

1. Open `https://semaphore.<domain>`, choose "Sign in with Authelia", complete
   the Authelia login, and confirm Semaphore lands you on its dashboard as
   that user.
2. Open `https://terrakube.<domain>`, choose Authelia at the Dex login screen,
   and confirm it also authenticates (admin-group caveat above still applies).
3. If Authelia is unreachable (maintenance, misconfiguration): both apps still
   offer their original login — Semaphore's local admin, Terrakube's GitHub
   connector — so a broken Authelia integration never locks anyone out.

**Fallback to local admin:** log in to Semaphore as `SEMAPHORE_ADMIN` with
`SEMAPHORE_ADMIN_PASSWORD` (from OpenBao); it is never removed by adding SSO.

## Semaphore as the Ansible run platform

Semaphore is UI, scheduling, and audit only — the run mechanism is the same
certificate-signed SSH path a workstation converge uses
(ansible-proxmox's `scripts/run-ansible.sh`: mints an ephemeral ed25519 key,
signs it via the OpenBao SSH CA, never touches disk, revokes its OpenBao token
on exit). `compose/semaphore/Dockerfile` adds the tools that script needs
(curl, jq, ssh, git, and the OpenBao CLI) on top of the pinned upstream image.

**Repository checkouts hold no stored git credential.** The image installs
`scripts/git-credential-openbao.sh` as a git credential helper, scoped to
github.com in system git config, so every clone and submodule update mints an
ephemeral GitHub App installation token from OpenBao's GitHub secrets engine
under the execution plane's own AppRole. Nothing is written to disk, and the
token comes from the all-repo read permission set, so a checkout can read a
private repository and can never write one. That AppRole's policy has to grant
the read permission-set token path or every clone fails authenticating.
`tests/git-credential-openbao.test.sh` covers the helper's offline behaviour.

The helper reads its address and AppRole pair from the environment, and a
checkout subprocess does not inherit the container's: Semaphore builds that
environment from `PATH` plus the names in `SEMAPHORE_FORWARDED_ENV_VARS`
alone. Those three names are listed there in `compose/docker-compose.yml`. A
clone failing with the helper reporting an unset address means that list, not
the credential. The value must be a JSON array — Semaphore panics at startup
on anything else.

Run refs, preview-ref runs and the task-duration rail:
[semaphore-refs.md](semaphore-refs.md).

**Nothing is created in the Semaphore UI.** The projects (one per run lane,
listed in `tofu/semaphore/project.tf`), repositories,
inventories, environments, templates and schedules are declared in
`tofu/semaphore/` and applied as a Terrakube job, the same way `tofu/terrakube/`
declares Terrakube's own organization and workspaces. Creating any of these by
hand produces an object OpenTofu does not manage and will not reconcile.
A template that changes project gets a new numeric id on apply, so anything
that dispatches by template id needs its id map republished after that apply.

Two things that are *not* in that root, each for a stated reason:

- **The API token it authenticates with.** Minted by
  `scripts/provision-semaphore-token.sh` against the local break-glass admin and
  merge-patched into the platform KV path. Generate-if-absent, called from
  `deploy.sh`, so it is a no-op on every deploy after the first. A token cannot
  be a compose variable because it can only be minted against a server that is
  already up and migrated.
- **The run credentials.** `BAO_ADDR`, the ansible-converge AppRole pair, the
  Splunk HEC token and the Nautobot read-only token are passed into the
  container by `compose/docker-compose.yml` and inherited by every task process.
  They are deliberately *not* Semaphore Environment secrets: that provider
  persists a secret's value in OpenTofu state, and this estate mints credentials
  rather than copying them. `deploy.sh` warns by name when one is absent.

Two inventories are declared, and the second is a gate rather than a duplicate:
`homelab-tofu` points at `inventory/hosts.yml`, whose hosts are added by the
`load_tofu` play at run time, and `homelab-nautobot` points at the existing
opt-in Nautobot GraphQL inventory. Neither stores a copy of any host. A
scheduled, read-only drift report compares the two, which is the evidence a
future cutover to Nautobot-sourced inventory should rest on.

Schedules require an explicit template opt-in. Two read-only checks run daily;
`splunk-weekly-update` is the one declared mutating exception and runs at 22:17
UTC every Thursday with `splunkbase_sync_fail_open=false`. A precondition fails
the plan if a cron and template opt-in drift apart or another mutating template
is marked scheduled.

Every Ansible template invokes the recap wrapper, which is on `PATH` in the
image:

```bash
semaphore-run-ansible.sh ./scripts/run-ansible.sh <playbook> \
  --limit <hosts>,localhost --diff
```

The wrapper loads the run environment before the playbook starts. It re-execs
itself through `openbao-exec-env.sh` over three KV documents, one per mount,
so each value lives on exactly one tier. Playbooks read plain environment
variables:

| Document | Holds |
| --- | --- |
| `config/platform/ansible/env` | topology: addresses, names, identifiers |
| `secret/platform/ansible/env` | internal-only secrets |
| `secrets-external/platform/ansible/env` | publicly reachable secrets |

Run tracing uses two keys in `config/platform/ansible/env`. The playbook
repository's `ansible.cfg` turns on the native
`community.general.opentelemetry` callback:

| Key | Value |
| --- | --- |
| `ANSIBLE_OPENTELEMETRY_ENABLED` | `true`. The callback runs only when this is set. |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | Base OTLP/HTTP URL of the trace receiver (FQDN, no path) |

The ansible-converge AppRole reads all three documents. A converge of the OpenBao nodes
themselves is the one run that does not go through Semaphore: its inputs are
the seal key and the provisioning identities, which cannot be served by the
store they unseal, so that play runs from a workstation under the run wrapper
for secret zero.

Two non-negotiable details, both burned this estate before:

- `--limit` must always include `localhost`, or the tofu-inventory load
  silently no-ops and the play does nothing at rc 0.
- `--diff` only — never add a `--check` dry-run step.

A third failure mode: `run-ansible.sh` can exit 0 on a run interrupted mid-play
with no PLAY RECAP, which reads as a no-op success on a half-finished converge
(Vikunja 1843). `semaphore-run-ansible.sh` (on `PATH` in the Semaphore image)
wraps the call instead. No recap means the run state is
UNKNOWN and is a failure. A recap with any failed or unreachable host is a
failure. A recap covering only `localhost` (the real target never ran) is also
a failure. These checks run only once a recap exists. Every template should
call the wrapper instead of `run-ansible.sh` directly.

## Foundation blockers and hardening backlog

- Provision the nine exact-claim OpenBao JWT roles and migrate each consumer to
  ephemeral provider credentials. The workspace declarations alone do not
  grant secret access.
- Mirror the Terrakube extensions repository and Terraform compatibility
  release index inside the homelab before removing
  `TerrakubeToolsRepository` and `CustomTerraformReleasesUrl`. No internal
  endpoint exists today, so none is invented here.
- Mirror pinned images, OpenTofu releases, providers, and modules; then prove
  a clean executor run with WAN egress blocked.
- Done: Semaphore Authelia OIDC (local admin kept as break-glass, not dropped)
  and Semaphore-as-Ansible-run-platform wiring — see "Semaphore SSO" and
  "Semaphore as the Ansible run platform" above. Remaining gap: the Dex
  `authelia` connector authenticates but does not yet carry an org-qualified
  group Terrakube's admin check accepts (see the connector's own comment) —
  reshaping Authelia's group claim, or accepting a bare-group admin check
  change in tofu/terrakube, is still open.
- Prometheus scrape (Spring actuator + cAdvisor) via the existing prometheus LXC.
- Dedicated RustFS access policy (today: dedicated key, full-access MVP).

## Targeted apply

See [targeted-apply.md](targeted-apply.md).
