#!/usr/bin/env bash
# Deploy the platform compose stack to the iac-platform VM over SSH.
#
# Secrets come from OpenBao (secret/platform/terrakube/main) via
# scripts/openbao-exec-env.sh — the fleet's single source for these live-service
# runtime credentials. The caller uses a short-lived token obtained through a
# native OpenBao human or workload authentication method.
# openbao-exec-env exports the KV keys into this process; docker compose
# interpolates them into container definitions on the remote engine. Nothing
# secret is written to disk on either end, and no macOS keychain is touched.
#
# Per the no-IP-references rule the deploy target is the VM's FQDN (DEPLOY_HOST),
# which is itself real-domain-bearing and so comes from OpenBao, not a default.
#
# Bind-mount sources resolve on the remote daemon, so the two non-secret config
# files compose mounts (dex config, postgres initdb) are shipped to a stable VM
# path first — streamed as tar into a root helper container over the docker
# connection (the VM has no rsync and the ssh login can't write the root-owned
# path); the compose file mounts them from there.
#
# Usage:
#   scripts/deploy.sh                    deploy the whole stack
#   scripts/deploy.sh --restart SERVICE  force-recreate SERVICE (no deps,
#                                        rebuilds its image when it has a
#                                        build section (semaphore), no file
#                                        shipping, no Semaphore environment
#                                        sync). SERVICE must be a service in
#                                        compose/docker-compose.yml.
#                                        Never restart semaphore from a Semaphore task.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BAO_PATH="secret/platform/terrakube/main"
# Authelia OIDC client secrets (semaphore + terrakube-dex) live in the shared
# Authelia secrets path, not this stack's own OpenBao path.
AUTHELIA_BAO_PATH="secret/apps/authelia"
# The Semaphore runner's shared self-registration token.
SEMAPHORE_BAO_PATH="secret/apps/semaphore"
EXEC_ENV="$REPO_ROOT/scripts/openbao-exec-env.sh"
# Stable VM path the compose file mounts the two non-secret config dirs from.
VM_CONFIG_DIR="/var/lib/platform/compose"

# Second entry: OpenBao KV is already exported into the environment, so the real
# deploy runs in a normal shell — no nested sh -c quoting.
if [ "${1:-}" = "--inner" ]; then
  restart_service="${2:-}"
  case "${DEX_GITHUB_CLIENT_ID:-}${DEX_GITHUB_CLIENT_SECRET:-}" in
    *CHANGEME*)
      echo "OpenBao $BAO_PATH still has CHANGEME Dex GitHub credentials." >&2
      echo "Write the GitHub OAuth app client id/secret to that path." >&2
      exit 1 ;;
  esac

  # Compose reads env files in order; inherited shell values take precedence.
  # Check only the inherited names so compose/.env can override the example.
  inherited_env="$(compgen -e)"
  # compose/.env holds site values only. A pin there would shadow the
  # Renovate-tracked one, and real-domain values come from OpenBao alone.
  local_forbidden="$(awk '/^# renovate:/ { getline; sub(/=.*/, ""); print }' "$REPO_ROOT/compose/.env.example")
DOMAIN
TK_OUTPUT_ENDPOINT
DEPLOY_HOST
OPENBAO_OIDC_ISSUER
SEMAPHORE_ADMIN_EMAIL"
  for env_file in "$REPO_ROOT/compose/.env.example" "$REPO_ROOT/compose/.env"; do
    forbidden=""
    [ "$env_file" = "$REPO_ROOT/compose/.env.example" ] || forbidden="$local_forbidden"
    if [ -f "$env_file" ]; then
      # `|| [ -n "$k" ]` so a final line with no trailing newline is not dropped.
      while IFS='=' read -r k v || [ -n "$k" ]; do
        case "$k" in '' | \#*) continue ;; esac
        if grep -qxF -- "$k" <<<"$forbidden"; then
          echo "$k must not be set in compose/.env: pins come from compose/.env.example, real-domain values from OpenBao" >&2
          exit 1
        fi
        if ! grep -qxF -- "$k" <<<"$inherited_env"; then
          export "$k=$v"
        fi
      done <"$env_file"
    fi
  done

  # DEX_GITHUB_ORG/TEAM are required because docker-compose composes
  # TERRAKUBE_ADMIN_GROUP from them. Unset, compose interpolates empty strings
  # and Terrakube's admin group silently becomes ":" — every login authenticates
  # and then has no admin rights, which reads as a broken UI rather than a
  # config error.
  for name in DEX_GITHUB_CLIENT_ID DEX_GITHUB_CLIENT_SECRET \
    TK_DYNAMIC_CREDENTIAL_PUBLIC_KEY TK_DYNAMIC_CREDENTIAL_PRIVATE_KEY; do
    [ -n "${!name:-}" ] || { echo "$name missing from OpenBao $BAO_PATH" >&2; exit 1; }
  done
  for name in DEX_GITHUB_ORG DEX_GITHUB_TEAM DEX_AUTHELIA_CLIENT_ID; do
    [ -n "${!name:-}" ] || { echo "$name missing from the compose env files under $REPO_ROOT/compose" >&2; exit 1; }
  done
  # Non-secret workspace selectors consumed by the OpenBao role defaults in
  # ansible-proxmox-apps. The API sync below is the runtime environment source.
  : "${OPENBAO_TERRAKUBE_NETWORK_WORKSPACE:?OPENBAO_TERRAKUBE_NETWORK_WORKSPACE must be set in the deploy environment}"
  : "${OPENBAO_TERRAKUBE_AWS_WORKSPACE:?OPENBAO_TERRAKUBE_AWS_WORKSPACE must be set in the deploy environment}"
  : "${MEDIA_STACK_REPO_URL:?MEDIA_STACK_REPO_URL must be set in the deploy environment}"

  # The Authelia path stores these under the Ansible role's own per-client
  # variable names (roles/authelia in ansible-proxmox-apps declares them in
  # openbao_generated_app_secrets.authelia, and openbao-exec-env.sh exports
  # every key VERBATIM). Map them onto the names compose interpolates rather
  # than renaming the store: the Authelia role reads those keys by that name
  # too, so renaming there to suit this consumer would break the producer.
  : "${SEMAPHORE_OIDC_CLIENT_SECRET:=${authelia_oidc_semaphore_client_secret:-}}"
  : "${DEX_AUTHELIA_CLIENT_SECRET:=${authelia_oidc_terrakube_dex_client_secret:-}}"
  export SEMAPHORE_OIDC_CLIENT_SECRET DEX_AUTHELIA_CLIENT_SECRET

  # Same fail-loud guard as above, for the Authelia-sourced values: an unset
  # SEMAPHORE_OIDC_CLIENT_SECRET or DEX_AUTHELIA_CLIENT_SECRET would
  # compose-interpolate to an empty string, rendering an OIDC login button that
  # always fails instead of refusing to deploy.
  for name in SEMAPHORE_OIDC_CLIENT_SECRET DEX_AUTHELIA_CLIENT_SECRET; do
    [ -n "${!name:-}" ] || { echo "$name missing from OpenBao $AUTHELIA_BAO_PATH" >&2; exit 1; }
  done

  # The plane's own AppRole pair is the one thing a Semaphore run cannot fetch
  # for itself: it is what logs in to fetch everything else. Every other value
  # a run needs comes from OpenBao at run time (scripts/semaphore-run-ansible.sh
  # exports the run-environment documents before the playbook starts), so an
  # environment without this pair is a plane that cannot run anything, and the
  # deploy refuses rather than publish an environment that fails at the first
  # login of every task.
  for _var in BAO_ADDR OPENBAO_APPROLE_SEMAPHORE_ROLE_ID OPENBAO_APPROLE_SEMAPHORE_SECRET_ID; do
    [ -n "${!_var:-}" ] || { echo "$_var missing — the Semaphore run environment cannot be published without it" >&2; exit 1; }
  done

  host="${DEPLOY_HOST:?DEPLOY_HOST missing from OpenBao}"

  # Single-service restart: the same guards, host and project name as a full
  # deploy, but recreate only the named service. `up -d` alone leaves a hung
  # container whose config and image are unchanged untouched; --force-recreate
  # replaces it, --no-deps keeps its dependencies running, and --build rebuilds
  # a locally built service and is a no-op for image-only services.
  if [ -n "$restart_service" ]; then
    compose=(docker --host "$host" compose
      --project-name iac-platform
      --project-directory "$REPO_ROOT/compose"
      --env-file "$REPO_ROOT/compose/.env.example"
      --env-file "$REPO_ROOT/compose/.env")
    if ! "${compose[@]}" config --services | grep -qxF -- "$restart_service"; then
      echo "Unknown service '$restart_service'; compose services:" >&2
      "${compose[@]}" config --services >&2
      exit 1
    fi
    "${compose[@]}" up -d --force-recreate --no-deps --build "$restart_service"
    echo "Recreated service '$restart_service'."
    exit 0
  fi
  # Ship the two non-secret config dirs into the (root-owned) VM path via a root
  # helper container over the docker connection: the VM has no rsync and the ssh
  # login cannot write under /var/lib/platform. tar streams in; rm -rf clears any
  # empty dirs Docker auto-created from an earlier mount of a missing source.
  tar -C "$REPO_ROOT/compose" -cf - dex postgres \
    | docker --host "$host" run -i --rm -v "$VM_CONFIG_DIR:/dest" busybox \
        sh -c 'rm -rf /dest/dex /dest/postgres && tar -C /dest -xf -'

  # The UI's static bundle reads window._env_ from /env-config.js at runtime and
  # the image ships none, so generate it from $DOMAIN (non-secret public URLs)
  # and ship it to the same VM path the compose file mounts into the container.
  env_js="window._env_ = {
  REACT_APP_TERRAKUBE_API_URL: \"https://terrakube-api.${DOMAIN}/api/v1/\",
  REACT_APP_CLIENT_ID: \"terrakube-app\",
  REACT_APP_AUTHORITY: \"https://terrakube-dex.${DOMAIN}/dex\",
  REACT_APP_REDIRECT_URI: \"https://terrakube.${DOMAIN}\",
  REACT_APP_REGISTRY_URI: \"https://terrakube-registry.${DOMAIN}\",
  REACT_APP_SCOPE: \"email openid profile offline_access groups\",
  REACT_APP_TERRAKUBE_SEND_COOKIES: \"false\"
}
"
  printf '%s' "$env_js" \
    | docker --host "$host" run -i --rm -v "$VM_CONFIG_DIR:/dest" busybox \
        sh -c 'mkdir -p /dest/ui && cat > /dest/ui/env-config.js'

  # --build: semaphore is the only service built from a local Dockerfile
  # (compose/semaphore/Dockerfile); without this flag compose only builds it
  # the first time and a later Dockerfile edit would deploy stale image content.
  docker --host "$host" compose \
    --project-name iac-platform \
    --project-directory "$REPO_ROOT/compose" \
    --env-file "$REPO_ROOT/compose/.env.example" \
    --env-file "$REPO_ROOT/compose/.env" \
    up -d --remove-orphans --build

  # Idempotent post-deploy: promote the operator's OIDC-created Semaphore user
  # to admin once they've completed their first SSO login. The login is never
  # hardcoded — it comes from OpenBao like every other identity value here.
  # A no-op if already admin (change-by-login only sets fields you pass); a
  # clean skip, not a failure, when the login isn't configured yet or the user
  # hasn't logged in via SSO yet (true on every first bring-up).
  if [ -n "${SEMAPHORE_SSO_ADMIN_LOGIN:-}" ]; then
    found=false
    for _ in 1 2 3 4 5; do
      if docker --host "$host" exec semaphore semaphore user get --login "$SEMAPHORE_SSO_ADMIN_LOGIN" >/dev/null 2>&1; then
        found=true
        break
      fi
      sleep 2
    done
    if [ "$found" = true ]; then
      docker --host "$host" exec semaphore semaphore user change-by-login \
        --login "$SEMAPHORE_SSO_ADMIN_LOGIN" --admin
      echo "Promoted Semaphore user '$SEMAPHORE_SSO_ADMIN_LOGIN' to admin (idempotent)."
    else
      echo "Semaphore user '$SEMAPHORE_SSO_ADMIN_LOGIN' not found yet (no SSO login yet, or container still starting) — skipping admin promotion."
    fi
  fi

  # Validate the API token tofu/semaphore/ authenticates with, and mint it only
  # when absent or rejected. It runs here rather than before `up` because a
  # replacement can only be minted against a server that is already serving.
  DEPLOY_HOST="$host" "$REPO_ROOT/scripts/provision-semaphore-token.sh"

  # The converge agent's own token (task_runner-only user, tofu/semaphore/users.tf).
  # Optional for the platform itself, so a failure here warns instead of failing
  # the deploy: until ansible-secrets-management declares the agent-tier leaf,
  # the write is refused, and the agent simply stays without a token.
  DEPLOY_HOST="$host" "$REPO_ROOT/scripts/provision-semaphore-token.sh" agent \
    || echo "WARN: the Semaphore converge agent's token was not provisioned; the agent stays unusable until a later deploy succeeds." >&2

  # Delegated executor identities are optional until their users and OpenBao
  # ACLs are present. Missing users skip cleanly; a failed write warns so the
  # platform deploy can complete while the relevant AppRole is still pending.
  for profile in executor-ro executor-run; do
    DEPLOY_HOST="$host" "$REPO_ROOT/scripts/provision-semaphore-token.sh" "$profile" \
      || echo "WARN: Semaphore $profile token was not provisioned; its workstation AppRole stays without a token until a later deploy succeeds." >&2
  done

  # Inject runtime credentials into each project's "homelab" environment so
  # task worker processes inherit them (Semaphore LocalJob does not inherit
  # container os.Environ unless mapped in the project environment template).
  # Discover current projects by API: ids and membership depend on Tofu state.
  sem_token="$(docker --host "$host" exec semaphore semaphore users token create --login "${SEMAPHORE_ADMIN:-admin}" --name deploy-env-sync 2>&1 | tail -n 1 | tr -d '\r\n')" || true
  if [ -n "$sem_token" ]; then
    if [ "${#sem_token}" -lt 16 ] || printf '%s' "$sem_token" | grep -qiE 'error|usage|not found'; then
      echo "ERROR: Semaphore did not return a usable API token for environment sync." >&2
      exit 1
    fi
    sync_failed=0
    projects_json=""
    for _ in {1..15}; do
      projects_json="$(docker --host "$host" exec semaphore curl -sf --max-time 5 \
        -H "Authorization: Bearer $sem_token" \
        http://127.0.0.1:3000/api/projects 2>/dev/null)" || projects_json=""
      printf '%s' "$projects_json" | jq -e 'type == "array" and length > 0' >/dev/null 2>&1 && break
      sleep 2
    done
    if ! printf '%s' "$projects_json" | jq -e 'type == "array" and length > 0' >/dev/null 2>&1; then
      echo "ERROR: Semaphore API returned no projects; the environment sync cannot proceed." >&2
      sync_failed=1
    fi
    project_ids="$(printf '%s' "$projects_json" | jq -r 'if type == "array" then .[].id | select(type == "number") else empty end' 2>/dev/null || true)"
    if [ -z "$project_ids" ]; then
      echo "ERROR: Semaphore API returned no project ids; the environment sync cannot proceed." >&2
      sync_failed=1
    fi
    while IFS= read -r project_id; do
      [ -n "$project_id" ] || continue
      project_name="$(printf '%s' "$projects_json" | jq -r --argjson id "$project_id" '.[] | select(.id == $id) | .name')"
      environments_json="$(docker --host "$host" exec semaphore curl -sf \
        -H "Authorization: Bearer $sem_token" \
        "http://127.0.0.1:3000/api/project/$project_id/environment" 2>/dev/null)" || environments_json=""
      environment_id="$(printf '%s' "$environments_json" | jq -r '.[] | select(.name == "homelab") | .id' 2>/dev/null || true)"
      if [ -z "$environment_id" ]; then
        echo "ERROR: project '$project_name' has no 'homelab' environment; the environment sync cannot proceed." >&2
        sync_failed=1
        continue
      fi
      # Secret-zero only. Everything a playbook, callback or inventory plugin
      # reads is exported from OpenBao before the run starts; the one
      # template that is not an Ansible run wraps itself the same way
      # (scripts/nautobot-drift.sh in its repository). The address is here
      # too because the exporter gates on it before it can read anything.
      payload="$(jq -nc \
        --argjson id "$environment_id" \
        --argjson project_id "$project_id" \
        --arg bao "$BAO_ADDR" \
        --arg sem_role "$OPENBAO_APPROLE_SEMAPHORE_ROLE_ID" \
        --arg sem_secret "$OPENBAO_APPROLE_SEMAPHORE_SECRET_ID" \
        --arg network_workspace "$OPENBAO_TERRAKUBE_NETWORK_WORKSPACE" \
        --arg aws_workspace "$OPENBAO_TERRAKUBE_AWS_WORKSPACE" \
        --arg media_stack_repo_url "$MEDIA_STACK_REPO_URL" \
        --arg issues_channel "C0B42KTRF6G" \
        '{
          id: $id,
          project_id: $project_id,
          name: "homelab",
          env: ({
            BAO_ADDR: $bao,
            OPENBAO_APPROLE_SEMAPHORE_ROLE_ID: $sem_role,
            OPENBAO_APPROLE_SEMAPHORE_SECRET_ID: $sem_secret,
            OPENBAO_TERRAKUBE_NETWORK_WORKSPACE: $network_workspace,
            OPENBAO_TERRAKUBE_AWS_WORKSPACE: $aws_workspace,
            MEDIA_STACK_REPO_URL: $media_stack_repo_url,
            SLACK_HERMES_ISSUES_CHANNEL: $issues_channel
          } | tojson),
          json: "{}"
        }')"
      # This PUT is the only writer of that environment: a failed write
      # leaves whatever was there before, so it fails the deploy instead of
      # reporting a sync that did not happen. The response body echoes the
      # environment and is never printed. The payload goes in on stdin: it keeps
      # the AppRole pair out of curl's argv, and `exec -i` must not inherit the
      # loop's stdin, which would swallow every remaining project id.
      put_status="$(printf '%s' "$payload" | docker --host "$host" exec -i semaphore curl -s -o /dev/null -w '%{http_code}' -X PUT \
        -H "Authorization: Bearer $sem_token" \
        -H "Content-Type: application/json" \
        --data-binary @- \
        "http://127.0.0.1:3000/api/project/$project_id/environment/$environment_id" 2>/dev/null)" || put_status="000"
      case "$put_status" in
        2*) echo "Synced runtime credentials to Semaphore project '$project_name' (HTTP $put_status)." ;;
        *)
          echo "ERROR: Semaphore project '$project_name' environment sync failed (HTTP $put_status); that project's environment is unchanged." >&2
          sync_failed=1
          ;;
      esac
    done <<< "$project_ids"
    # This block mints a fresh API token on every deploy, so it revokes the
    # one it minted regardless of loop outcome. A Semaphore API token does
    # not expire on its own and is not scoped below its owner, which makes an
    # unrevoked one a standing credential rather than a deploy-time detail.
    docker --host "$host" exec semaphore curl -sf -X DELETE \
      -H "Authorization: Bearer $sem_token" \
      "http://127.0.0.1:3000/api/user/tokens/$sem_token" >/dev/null 2>&1 \
      || echo "WARNING: could not revoke the deploy-env-sync API token; revoke it by hand."
    [ "$sync_failed" -eq 0 ] || exit 1
  else
    echo "ERROR: could not mint a Semaphore API token, so no project environment was synced." >&2
    exit 1
  fi

  # The --inner branch is the whole deploy; without this the script falls
  # through to the re-exec below and deploys again, forever. The loop is
  # bounded only by the OpenBao token's TTL, so it presents as a deploy that
  # "hangs" and then fails on an expired-token read, long after it succeeded.
  exit 0
fi

# First entry: parse arguments, verify local tooling, then re-exec self under
# OpenBao so the KV env is populated for the --inner branch above.
restart_service=""
case "${1:-}" in
  "") ;;
  --restart)
    restart_service="${2:-}"
    [ -n "$restart_service" ] || { echo "usage: deploy.sh [--restart SERVICE]" >&2; exit 2; } ;;
  *) echo "usage: deploy.sh [--restart SERVICE]" >&2; exit 2 ;;
esac
for bin in curl jq tar docker; do
  command -v "$bin" >/dev/null || { echo "$bin required (enter the dev shell)" >&2; exit 1; }
done
# The platform node may be powered off — if this can't connect, check it is on.
# Chained reads: openbao-exec-env.sh execs its command after exporting one
# path, so nesting further calls layers in each path's keys too — all three
# are exported into the same process before --inner runs. These three paths
# are all the deploy reads: the run-environment documents belong to the
# execution plane, which reads them itself at the start of every task
# (scripts/semaphore-run-ansible.sh), so the deploy identity needs no grant on
# them.
exec "$EXEC_ENV" "$BAO_PATH" -- "$EXEC_ENV" "$AUTHELIA_BAO_PATH" -- "$EXEC_ENV" "$SEMAPHORE_BAO_PATH" -- bash "${BASH_SOURCE[0]}" --inner "$restart_service"
