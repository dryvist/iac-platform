---
skill-groups: [core, git, homelab]
---
# AI Agents Configuration

## Repo Purpose

The homelab's central IaC management tier: **Terrakube** (OpenTofu management
plane — remote plan/apply, state + locking, workspaces-as-code) and
**Semaphore UI** (Ansible tier), one pinned docker-compose stack on the
`iac-platform` VM (mgmt VLAN). Every OpenTofu repo migrates its backend
here; all fleet roots use native OpenTofu through Terrakube.

## Laws and doctrine

- **No real domain in committed files.** `<domain>` in these docs is the
  internal base domain; the real value lives ONLY in OpenBao
  (`secret/platform/terrakube/main` — `DOMAIN`, `DEPLOY_HOST`,
  `TK_OUTPUT_ENDPOINT`, `SEMAPHORE_ADMIN_EMAIL`) and reaches compose/dex via
  `scripts/openbao-exec-env.sh`. Same for every consumer repo: tofu cloud blocks
  stay empty and take `TF_CLOUD_HOSTNAME` from the environment (also pulled from
  that OpenBao path).
- **FQDN LAW: never reference any system by IP:port.** Every system is reached
  via its valid-HTTPS FQDN behind the ACME wildcard cert
  (`<name>.<domain>`, Traefik ingress rows in tofu-proxmox
  `ingress.tf`). This applies to configs, scripts, docs, and conversation. If
  something lacks an FQDN, add the ingress row — don't use the IP.
- **Availability**: the platform runs **24/7** — its node's former nightly
  power-off (~22:00) was removed (ansible-proxmox#354). Consumers should still
  degrade gracefully when the platform is unreachable (maintenance, redeploy)
  via a reachability pre-check → clean skip. See
  [docs/runbook.md](docs/runbook.md).
- **OpenBao owns Terrakube workload identity and secrets**: Dex brokers human
  login through its GitHub and Authelia connectors (`compose/dex/config.yaml`).
  Terrakube jobs exchange their signed workspace identity for a
  short-lived, least-privilege OpenBao token. Never store provider credentials
  as Terrakube workspace variables; workspaces contain only the four non-secret
  dynamic-credential controls. Human-only: `tofu login` once per machine
  (browser). Agents never run or request a browser `tofu login`: they use the
  Terrakube team token from the secret store, and every plan, apply and state
  read runs through Terrakube. Procedure: the operator's `secrets` skill,
  section Terrakube (agents).
  There is deliberately no CI plan/apply and no CI token.
- **Secrets never in git plaintext**: deploy-time secrets live in OpenBao
  (`secret/platform/terrakube/main`), fetched at deploy by
  `scripts/openbao-exec-env.sh`. `compose/.env.example` carries committed
  non-secret defaults, including image pins; the gitignored `compose/.env`
  carries site-specific values and optional overrides.
- **The compose layer stays imperative** (`scripts/deploy.sh`): it must be
  rebuildable from git + native OpenBao authentication + a vzdump restore even
  when Terrakube is down. Terrakube organization and workspace configuration
  is managed in the `jpe-opentofu/tf-terrakube` repository.

- **A run that hits its time limit is a fault to find, never a limit to raise.**
  No Semaphore template of a group repository runs longer than 15 minutes, except
  the four that upgrade and restart a Proxmox node. When
  one is stopped, read its output, find the slow or hung step and fix that. Never
  raise `rail_sec` or `task_rail_default_sec`, add a name to
  `task_rail_unmeasured`, or edit the contract test to get a run through. See
  [semaphore-refs.md](https://github.com/jpe-opentofu/tf-semaphore/blob/main/docs/semaphore-refs.md#when-a-run-is-stopped-at-its-limit).

## Layout

- `compose/`: pinned Terrakube, Dex, Valkey, PostgreSQL, and Semaphore stack.
- Terrakube organization, teams, workspaces, and non-secret OpenBao
  workload-identity controls are managed in the `jpe-opentofu/tf-terrakube`
  repository.
- `scripts/`: OpenBao environment, deploy, and smoke-test entry points.
- `docs/`: bootstrap, migration, and operations runbooks.

## Conventions

- Host ports 28080-28084 must stay in lockstep with `iac_platform_ports` in
  tofu-proxmox `constants.tf` — the ingress rows reference those
  constants, this repo's `compose/.env.example` carries the same numbers.
- The Terrakube **executor is never published or fronted** — API-internal only.
- Image pins come from committed, Renovate-tracked `compose/.env.example`;
  `deploy.sh` loads it before gitignored `compose/.env`, which carries
  site-specific values and optional overrides. Redeploy + smoke test after
  every bump. Manual `pg_dumpall` before major bumps.
- Conventional commits; GPG-signed; never commit secrets — store references.
- Onboarding a new consumer root = one `terrakube_workspace_cli` in the
  `jpe-opentofu/tf-terrakube` repository, an exact-claim OpenBao JWT role in
  the OpenBao-owning repo, then the consumer's own cloud block. Provider
  secrets stay in OpenBao.

## Applying

- Terrakube configuration authenticates via `TERRAKUBE_ENDPOINT` and
  `TERRAKUBE_TOKEN` environment variables (PAT from the UI).
  `TF_VAR_openbao_address` supplies the non-secret internal OpenBao HTTPS
  endpoint; provider credentials never pass through the configuration.
- `deploy.sh` needs: OpenBao access for `scripts/openbao-exec-env.sh`, and SSH
  to `<vm-fqdn>`.
