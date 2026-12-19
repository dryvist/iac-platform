# Terrakube private object store

The Compose stack contains a private RustFS service named `terrakube-storage`.
It stores data under `/data` and publishes no host ports. Its console is
disabled. `terrakube-storage-init` creates a versioned bucket named by the
existing `TK_OUTPUT_BUCKET_NAME` value and applies the noncurrent-version
retention rule.

Terrakube's current services continue to use the existing `TK_OUTPUT_*`
settings. This store is separate and is not wired into their storage settings.

## Data location

Set `TK_STORAGE_DATA_DIR` in the ignored `compose/.env` to a directory on the
VM's mounted data disk. Mount that disk before deploying the stack, create the
directory, and set its owner to UID and GID `10001`, which RustFS uses inside
the container. The Compose file has no default for this path and refuses to
render when it is unset.

## Versioning and retention

The bucket name follows `TK_OUTPUT_BUCKET_NAME`. The init job enables bucket
versioning and retains noncurrent versions for `TK_STORAGE_NONCURRENT_DAYS`
days, defaulting to 90. Current versions have no expiration rule. Orphaned
delete markers are eligible for cleanup after their previous versions expire.

The RustFS server pin is `TK_STORAGE_VERSION=1.0.7`. The one-shot RustFS client
pin is `TK_STORAGE_INIT_VERSION=v0.1.38`. Both pins live in
`compose/.env.example`.

## Off-box replication

Replication is disabled while `TK_STORAGE_REPLICA_ENDPOINT` is unset or empty.
When set, the init job configures asynchronous replication from the private
bucket to `TK_STORAGE_REPLICA_BUCKET`. The target bucket exists and has
versioning enabled before the job runs. RustFS validates the target and its
credentials while configuring the rule. The rule copies existing objects and
new versions; it does not propagate source deletions, so the replica retains
objects removed from the source.

RustFS checks the target every 60 seconds. The operational target is a
replication lag of 15 minutes or less. Inspect progress and pending versions
with `rc bucket replication status` and `rc bucket replication diff`. When the
endpoint is cleared, the init job removes the source replication rule; it
leaves replica data in place.

## Restore

1. Mount the VM data disk at `TK_STORAGE_DATA_DIR` and restore its data when a
   disk snapshot is available. Start the Compose stack so RustFS and its bucket
   initializer become ready.
2. When the local data is unavailable, configure RustFS client aliases named
   `local` and `replica` using the values listed below. List versions for each
   required object in the replica and choose the version to restore.
3. Copy each selected version into the local bucket. This creates a new latest
   version while leaving the source replica unchanged:

   ```sh
   rc bucket version list "replica/${TK_STORAGE_REPLICA_BUCKET}/<key>" --json
   rc cp --version-id <version-id> \
     "replica/${TK_STORAGE_REPLICA_BUCKET}/<key>" \
     "local/${TK_OUTPUT_BUCKET_NAME}/<key>"
   ```

4. Read back the restored object and confirm the required state objects are
   present. Re-establish replication by setting `TK_STORAGE_REPLICA_ENDPOINT`
   and running the Compose deployment again.

Restoring this bucket does not change Terrakube's current storage endpoint;
the existing `TK_OUTPUT_*` values remain in effect.

## Variables and secrets

Runtime secrets are exported from OpenBao by `scripts/openbao-exec-env.sh` at
the existing `secret/platform/terrakube/main` path. Store only the named keys
there; no secret values belong in this repository.

- `TK_STORAGE_VERSION` and `TK_STORAGE_INIT_VERSION`: image pins in
  `compose/.env.example`.
- `TK_STORAGE_DATA_DIR`: required path in ignored `compose/.env`; it has no
  default.
- `TK_STORAGE_ROOT_USER` and `TK_STORAGE_ROOT_PASSWORD`: OpenBao keys with the
  same names.
- `TK_STORAGE_NONCURRENT_DAYS`: optional Compose value; it defaults to `90`.
- `TK_STORAGE_REPLICA_ENDPOINT`: optional value in ignored `compose/.env`; an
  empty value disables replication.
- `TK_STORAGE_REPLICA_BUCKET`: required in `compose/.env` when replication is
  enabled.
- `TK_STORAGE_REPLICA_ACCESS_KEY` and `TK_STORAGE_REPLICA_SECRET_KEY`: OpenBao
  keys with the same names. The target credential needs write access for
  replication and version-list/read access for recovery.
