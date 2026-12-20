# Terrakube executor routing

Compose runs three executor services as distinct network targets. Terrakube
dispatches each persistent job to the agent assigned to its workspace. The
organization agent records and workspace assignments live in the `tf-terrakube`
configuration; they use the corresponding service URL, such as
`http://terrakube-executor-1:8090`, without an API path. The API's
organization-level `TERRAKUBE_DEFAULT_EXECUTOR` URL takes precedence when it
is set. Otherwise, `AzBuilderExecutorUrl` is the fallback endpoint for
workspaces without an agent assignment and points to the first service.

Workspace assignment is static. Assigning workspaces across the three agents
spreads work across the three executor processes; a workspace always uses its
one configured agent. Each executor accepts one job at a time. A busy executor
returns HTTP 503, and Terrakube retries that workspace's dispatch on a later
scheduler trigger against the same assigned agent. Terrakube does not fail over
that job to another agent or automatically balance workspace assignments.
Runs within each workspace remain serialized, and this configuration does not
autoscale.

## Terrakube 2.34.3 source

- [`PersistentExecutorService`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/plugin/scheduler/job/tcl/executor/persistent/PersistentExecutorService.java#L73-L100) sends the job with `WebClient`; [`getExecutorUrl`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/plugin/scheduler/job/tcl/executor/persistent/PersistentExecutorService.java#L155-L179) selects the workspace agent URL before the single default URL.
- [`Agent`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/rs/agent/Agent.java#L21-L39), [`Organization`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/rs/Organization.java#L88-L95) and [`Workspace`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/rs/workspace/Workspace.java#L171-L177) show organization-owned agent records and one agent relation on a workspace.
- [`OnlineModeServiceImpl`](https://github.com/terrakube-io/terrakube/blob/2.34.3/executor/src/main/java/io/terrakube/executor/service/mode/online/OnlineModeServiceImpl.java#L32-L62) returns 503 when that executor is busy; [`ScheduleJob`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/plugin/scheduler/ScheduleJob.java#L590-L619) keeps the scheduler trigger for an unavailable executor.
- The API builds the client with [`ReactorNettyWebClientFactory`](https://github.com/terrakube-io/terrakube/blob/2.34.3/api/src/main/java/io/terrakube/api/plugin/http/ReactorNettyWebClientFactory.java#L48-L57). Reactor Netty's [`HttpClient.create()` default](https://projectreactor.io/docs/netty/release/reference/http-client.html#_connection_pool) uses a shared connection pool, so creating a `WebClient` per dispatch does not force a new connection.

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
