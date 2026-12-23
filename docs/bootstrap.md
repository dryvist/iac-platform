# Bootstrap (first-time bring-up)

One-time sequence from zero to a working platform. Ongoing operations live in
[runbook.md](runbook.md).

## Prerequisites (manual, outside this repo)

1. **VM + ingress applied** — tofu-proxmox PR with the `iac-platform` VM
   (deployment.json), the six ingress rows, and the `iac_platform_ports`
   constants is merged and applied. `<vm-fqdn>` resolves and is
   SSH-reachable; `terrakube*.<domain>` / `semaphore.<domain>`
   route (502 until the stack is up — expected).
2. **GitHub OAuth app for Dex**: create an OAuth app whose authorization
   callback URL is `https://terrakube-dex.<domain>/dex/callback`. Store its
   client ID and secret at `secret/platform/terrakube/main` as
   `DEX_GITHUB_CLIENT_ID` and `DEX_GITHUB_CLIENT_SECRET`.

   Set `DEX_GITHUB_ORG` and `DEX_GITHUB_TEAM` (the team **slug**, since the
   connector sets `teamNameField: slug`) in `compose/.env`, not in the secret
   store — they are configuration, not credentials, and `compose/.env.example`
   is where they are documented.

   Those two are the only place admin membership is written. The Dex
   connector grants exactly that team, docker-compose composes
   `TERRAKUBE_ADMIN_GROUP` as `${DEX_GITHUB_ORG}:${DEX_GITHUB_TEAM}`, and the
   `terrakube_team` resource in the
   [`jpe-opentofu/tf-terrakube`](https://github.com/jpe-opentofu/tf-terrakube)
   repository builds the same org-qualified name. All three must agree or
   login succeeds while granting nothing, so they are derived and never
   written out separately.

   A GitHub connector emits an org-qualified group; an OIDC connector emits a
   bare one. Moving off GitHub therefore means changing the team name shape
   too, not just the connector block.
3. **Terrakube workload signing key**: `./scripts/provision-signing-key.sh`
   (under `BAO_ADDR` + a native `BAO_TOKEN`) mints the RSA keypair for
   Terrakube's per-job JWTs and writes the public PEM and unencrypted PKCS#8
   private PEM to `secret/platform/terrakube/main` as
   `TK_DYNAMIC_CREDENTIAL_PUBLIC_KEY` and `TK_DYNAMIC_CREDENTIAL_PRIVATE_KEY`.
   It is generate-if-absent (a no-op once the keypair exists), so it is safe to
   run before every deploy. The compose deployment mounts the pair as
   environment-sourced Docker secrets; neither key is committed. Without them
   the API's `/.well-known/jwks` returns `{"keys":null}` and no run can sign a
   workload-identity JWT.
4. **Terrakube object-store access key**: configure the access key pair as
   `TK_OUTPUT_ACCESS_KEY` and `TK_OUTPUT_SECRET_KEY` in OpenBao at
   `secret/platform/terrakube/main`. When the Compose stack starts,
   `terrakube-storage-init` creates the versioned bucket named by
   `TK_OUTPUT_BUCKET_NAME`. Terrakube uses the private endpoint
   `http://terrakube-storage:9000` inside the stack. When using an AWS client
   against the store, ensure an unrelated `AWS_SESSION_TOKEN` is unset —
   RustFS rejects requests carrying an STS session token ("check claims failed
   / invalid token2").
5. **Docker engine on the VM**: Docker CE + compose plugin from the official
   Docker apt repo (Debian bookworm's own `docker-compose` is v1 — too old for
   this compose file); deploy user in the `docker` group.
6. **Native OpenBao access**: authenticate with an enabled human or workload
   method and export `BAO_ADDR` plus its short-lived `BAO_TOKEN`. No cloud
   secret store or keychain participates in this flow.

Platform-VM facts recorded during first bring-up: the VM's CPU type must be
`x86-64-v2` (its node's Nehalem Xeons lack AES-NI, so the terraform module's
`x86-64-v2-AES` default cannot boot there — set in deployment.json), and the
clone template must exist on the target node (offline-migrate it over and back
via the Proxmox API for the one clone).

## Bring-up

```bash
# Set these first:
# OPENBAO_TERRAKUBE_NETWORK_WORKSPACE and
# OPENBAO_TERRAKUBE_AWS_WORKSPACE to declared workspace names.
# Set MEDIA_STACK_REPO_URL to the media-stack repository clone URL first.
# Optional: WALL_REPO_GRAPH_REPO, the owner/name of the repository whose releases
# hold the repository map. Unset, the wall serves no map.
./scripts/deploy.sh   # compose up (by FQDN)
./scripts/openbao-exec-env.sh secret/platform/terrakube/main -- \
  ./scripts/smoke-test.sh                 # health + Terrakube private-store roundtrip
```

Browser: `https://terrakube.<domain>` → Login with OpenBao → authenticate with
an enabled OpenBao human auth method → confirm the Organizations page offers
admin actions through the `terrakube-admins` group mapping.

A nonempty `clerk_workspaces` value creates the `<organization>:terrakube-clerk`
team with no organization-wide permissions. It grants `manage_job` only on the
listed workspaces. The `clerk_plan_apply` template runs a plan, waits for
approval by the clerk team, then applies.

## Terrakube configuration

The organization, teams, templates, and workspaces are managed in the
[`jpe-opentofu/tf-terrakube`](https://github.com/jpe-opentofu/tf-terrakube)
repository. Its `iac-platform` workspace holds the manager's state in
Terrakube. Workspace configuration is applied from that repository after the
platform services are available.

## OpenBao workload roles

Before a workspace can plan, the OpenBao-owning root must enable JWT auth
against Terrakube's internal discovery endpoint and create one role named
`terrakube-<workspace-name>`. Each role binds the configured audience and the
exact Terrakube organization/workspace claims, then grants only that root's
secret paths. The workspace receives only these non-secret environment values:

- `ENABLE_DYNAMIC_CREDENTIALS_VAULT=1`
- `WORKLOAD_IDENTITY_VAULT_AUDIENCE=openbao.workload.identity`
- `WORKLOAD_IDENTITY_VAULT_AUTH_PATH=terrakube` (the JWT method's mount path;
  Terrakube otherwise defaults the login to `auth/jwt/login`)
- `VAULT_ADDR=https://openbao.<domain>`
- `WORKLOAD_IDENTITY_VAULT_ROLE=terrakube-<workspace-name>`

These four `WORKLOAD_IDENTITY_*` / `ENABLE_*` values are set on every workspace
by the Terrakube configuration repository, not by hand.

`VAULT_ADDR` is the variable name required by Terrakube's native integration;
the endpoint and implementation are OpenBao. Validate the unauthenticated
Terrakube `/.well-known/openid-configuration` and `/.well-known/jwks` endpoints,
then prove cross-workspace denial before migrating state.

## Per-machine login (human-only, any machine, zero keychain)

Agents never run or request a browser `tofu login`: they use the Terrakube
team token from the secret store, and every plan, apply and state read runs
through Terrakube. Procedure: the operator's `secrets` skill, section
Terrakube (agents).

```bash
tofu login terrakube-api.<domain>
```

On a machine without a global `tofu` (e.g. a nix-darwin host that only gets
it via per-repo dev shells), stay policy-compliant with an ephemeral shell:

```bash
nix shell nixpkgs#opentofu -c tofu login terrakube-api.<domain>
```

The credential lands in `~/.terraform.d/credentials.tfrc.json`; from then on
every repo with a cloud block plans/applies remotely from that machine.
