# iac-platform

Self-hosted IaC management tier: [Terrakube](https://terrakube.io) (OpenTofu
remote plan/apply, state + locking, workspaces-as-code) and
[Semaphore UI](https://semaphoreui.com) (Ansible), one pinned docker-compose
stack — zero keychain access, zero stored passwords, everything fronted by
valid-TLS FQDNs.

## Installation

First-time bring-up (VM, OAuth App, RustFS bucket, deploy, smoke test):
[docs/bootstrap.md](docs/bootstrap.md).

Dev shell (OpenTofu, OpenBao, AWS CLI):

```bash
direnv allow   # uses the committed .envrc → nix flake dev shell
```

## Usage

```bash
# Authenticate with a native OpenBao human/workload method first, then:
# Set these first:
# OPENBAO_TERRAKUBE_NETWORK_WORKSPACE and
# OPENBAO_TERRAKUBE_AWS_WORKSPACE to declared workspace names.
# Set MEDIA_STACK_REPO_URL to the media-stack repository clone URL first.
# Optional: WALL_REPO_GRAPH_REPO, the owner/name of the repository whose releases
# hold the repository map. Unset, the wall serves no map.
./scripts/deploy.sh
# Force-recreate one service only (e.g. a hung executor). The name must be a
# compose service:
./scripts/deploy.sh --restart terrakube-executor-1
./scripts/openbao-exec-env.sh secret/platform/terrakube/main -- \
  ./scripts/smoke-test.sh    # health + Terrakube private-store roundtrip
```

Consumer repos point their `cloud {}` block at
`terrakube-api.<domain>` and run plain `tofu plan` / `tofu apply` —
execution happens remotely on the platform's executor. People authenticate
once per machine with `tofu login terrakube-api.<domain>` (agents use a team
token instead; see AGENTS.md); applies
confirm interactively (or via the UI's native approval templates).

Workspace onboarding is managed in the
[`jpe-opentofu/tf-terrakube`](https://github.com/jpe-opentofu/tf-terrakube)
repository. Every workspace uses Terrakube's native OpenBao dynamic
credentials: a job exchanges its signed identity for a short-lived OpenBao
token, and no provider secret is stored in a Terrakube workspace.

The fleet foundation declares eight workspaces covering the platform itself,
GitHub governance, UniFi, production AWS, RunsOn, and three Proxmox roots.
Declaration does not migrate or apply any live state; follow the approval-gated
sequence in [docs/fleet-migration.md](docs/fleet-migration.md).

## Availability

The platform runs on a homelab node that stays powered on 24/7; its former
nightly power-off was removed (ansible-proxmox#354). Operations guidance, lock
recovery, backups, and rotation: [docs/runbook.md](docs/runbook.md).

## Contributing

Conventional commits, GPG-signed. Runtime secrets live in OpenBao
(`secret/platform/terrakube/main`), never in the repo. Image pin defaults live
in committed `compose/.env.example`; gitignored `compose/.env` carries
site-specific values and optional overrides.

## License

[Apache-2.0](LICENSE)

---

Part of the homelab/dryvist ecosystem — see
[docs.jacobpevans.com](https://docs.jacobpevans.com).
