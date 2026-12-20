# Terrakube executor pool

`TK_EXECUTOR_REPLICAS` sets the static executor pool size (default 3). The API
keeps its configured Compose service address; Terrakube 2.33+ admits one active
job per replica, retries busy executors, and serializes runs per workspace.
This allows up to three independent workspaces to run at once. The pool does
not autoscale.

Terrakube's [ephemeral executor mode](https://docs.terrakube.io/getting-started/deployment/ephemeral-agents)
creates Kubernetes Jobs and requires service-account and RBAC configuration,
so it does not apply to this Compose stack.

## Provider cache

Providers persist in the `executor_plugin_cache` volume
(`TF_PLUGIN_CACHE_DIR`). OpenTofu 1.10 and later use filesystem locking for
concurrent access to the global provider cache, so concurrent `tofu init`
operations can share this volume on a filesystem that supports locks
([OpenTofu release notes](https://opentofu.org/docs/v1.10/intro/whats-new/#global-provider-cache-lock)).
`terrakube-executor-cache-init` sets its owner on a full `deploy.sh` (not
`--restart`). `TF_REGISTRY_CLIENT_TIMEOUT`, `TF_REGISTRY_DISCOVERY_RETRY` and
`TF_PROVIDER_DOWNLOAD_RETRY` retry through brief WAN loss.
