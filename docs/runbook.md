# Runbook

## Availability

The platform VM's node now runs 24/7 — its former nightly
power-off (~22:00) was removed (ansible-proxmox#354). Notes that still apply:

- **Terrakube storage is private to the stack.** Terrakube's state, plans, and
  registry use the versioned RustFS service at
  `http://terrakube-storage:9000`. A run killed mid-flight leaves the workspace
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

Terrakube's Java AWS SDK talks to the stack's private RustFS service through
`http://terrakube-storage:9000` (path-style). If state writes fail with
checksum/XML errors after an image bump, suspect SDK flexible-checksums vs
RustFS. Contained fallback: re-add the upstream reference's bundled minio
service to the compose file temporarily and point `TK_OUTPUT_ENDPOINT` at it
while investigating.

## Backups / restore

Precious state = postgres volume (Terrakube org/workspace/lock DB + Semaphore)
and the versioned `terrakube-storage` bucket (Terrakube state, plans, and
registry). Layers:

1. `postgres-backup` sidecar: daily gzipped `pg_dumpall` ~12:00 into
   `/var/lib/platform/backups` on the VM disk (keeps 14).
2. vzdump of the whole VM (schedule inside the node's on-window).
3. The `terrakube-storage-data` volume resides on the guest's data disk; include
   that disk in snapshot and restore coverage.
4. Everything else is rebuildable from **git + the age key alone**:
   `deploy.sh` is deliberately imperative and never depends on Terrakube.

Restore drill: restore VM from vzdump → stack auto-starts → if postgres is
inconsistent, `gunzip -c pg_dumpall-<date>.sql.gz | psql` → resume workspace
configuration from the
[`jpe-opentofu/tf-terrakube`](https://github.com/jpe-opentofu/tf-terrakube)
repository if needed.

## Secret rotation

- Everything in OpenBao `secret/platform/terrakube/main` rotates via a KV write
  - redeploy.
- **PAT_SECRET / INTERNAL_SECRET rotation invalidates every issued Terrakube
  token** (user PATs) — plan for re-login on every machine.

## Executor pool

The static pool defaults to three replicas, with one job per executor and
workspace queueing preserved. See [Executor pool and cache](executor-pool.md)
for tuning and provider-cache ownership.

## Upgrades

Renovate pins live in `compose/.env.example`; `deploy.sh` loads it before
overrides. Smoke-test image bumps. Postgres stays on major 17; major upgrades
use planned dump/restore or `pg_upgrade`, never pin bumps.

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

[Semaphore as the Ansible run platform](runbook-semaphore.md)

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
  [Semaphore as the Ansible run platform](runbook-semaphore.md). Remaining
  gap: the Dex `authelia` connector authenticates but does not yet carry
  an org-qualified group Terrakube's admin check accepts (see the connector's
  own comment) — reshaping Authelia's group claim, or accepting a bare-group
  admin check change in the Terrakube configuration repository, is still open.
- Prometheus scrape (Spring actuator + cAdvisor) via the existing prometheus LXC.
- Dedicated RustFS access policy (today: dedicated key, full-access MVP).

## Targeted apply

See [targeted-apply.md](targeted-apply.md).
