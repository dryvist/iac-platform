# Semaphore as the Ansible run platform

Semaphore is UI, scheduling, and audit only — the run mechanism is the same
certificate-signed SSH path a workstation converge uses
(ansible-proxmox's `scripts/run-ansible.sh`: mints an ephemeral ed25519 key,
signs it via the OpenBao SSH CA, never touches disk, revokes its OpenBao token
on exit). `compose/semaphore/Dockerfile` adds the tools that script needs
(curl, jq, ssh, git, and the OpenBao CLI) on top of the pinned upstream image.

**Repository checkouts hold no stored git credential.** The image installs
`scripts/git-credential-openbao.sh` as a git credential helper, scoped to
github.com in system git config with path-aware requests, so every clone and
submodule update mints an ephemeral GitHub App installation token from
OpenBao's GitHub secrets engine for the repository owner's organization. The
helper requests only contents and metadata read, so a checkout can read a
private repository and cannot write one. Nothing is written to disk. The
AppRole policy grants access to the raw token path, and the helper uses the
named read permission set when Git does not provide a repository path.
`tests/git-credential-openbao.test.sh` covers the helper's offline behaviour.

The helper reads its address and AppRole pair from the environment, and a
checkout subprocess does not inherit the container's: Semaphore builds that
environment from `PATH` plus the names in `SEMAPHORE_FORWARDED_ENV_VARS`
alone. Those three names are listed there in `compose/docker-compose.yml`, and the
runner also passes `ANSIBLE_COLLECTIONS_PATH`, where runs keep their collections. A
clone failing with the helper reporting an unset address means that list, not
the credential. The value must be a JSON array — Semaphore panics at startup
on anything else.

Run refs, preview-ref runs and the task-duration rail:
[semaphore-refs.md](https://github.com/jpe-opentofu/tf-semaphore/blob/main/docs/semaphore-refs.md).

**Nothing is created in the Semaphore UI.** The projects (one per run lane),
repositories, inventories, environments, templates and schedules are declared in
[`jpe-opentofu/tf-semaphore`](https://github.com/jpe-opentofu/tf-semaphore) and
applied as a Terrakube job. The
[`jpe-opentofu/tf-terrakube`](https://github.com/jpe-opentofu/tf-terrakube)
repository declares Terrakube's organization and workspaces. Creating any of
these by hand produces an object OpenTofu does not manage and will not
reconcile.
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
| `ANSIBLE_OPENTELEMETRY_ENABLED` | `true`; callback runs only when enabled. |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | Receiver base OTLP/HTTP URL (FQDN, no path). |

The ansible-converge AppRole reads all three documents. A converge of the
OpenBao nodes is the one run that does not go through Semaphore. Its inputs are
the seal key and provisioning identities, which the store they unseal cannot
serve. That play runs from a workstation under the run wrapper for secret zero.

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
