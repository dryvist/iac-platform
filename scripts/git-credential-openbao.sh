#!/usr/bin/env bash
# git credential helper for the execution plane's github.com clones.
#
# Semaphore clones its repositories over HTTPS as an unattended process, and
# one of them carries a private submodule, so git needs a credential and has
# no terminal to ask for one. This mints an ephemeral GitHub App installation
# token from the OpenBao GitHub secrets engine on each request, using the
# execution plane's own AppRole, and hands it straight to git.
#
# The token exists only in this process's memory and on the `password=` line
# git reads: no cache file, no keychain, no environment export, nothing on
# disk. `store` and `erase` are no-ops because OpenBao is the store.
#
# Wired in the image with
#   git config --system credential.https://github.com.helper openbao
# which makes git exec `git-credential-openbao get` (PATH lookup, `get`
# appended by git itself).
set -euo pipefail

die() { echo "git-credential-openbao: $*" >&2; exit 1; }

bao_approle() {
  if command -v bao-approle >/dev/null 2>&1; then bao-approle "$@"
  else nix run "github:jpe-ansible/homelab-contracts/v5#bao-approle" -- "$@"; fi
}

[ "${1:-}" = "get" ] || exit 0

# The credential request: key=value lines terminated by a blank line. Consume
# it whatever the outcome — git expects the pipe drained.
host=""
request_path=""
has_path=false
while IFS= read -r line; do
  [ -z "${line}" ] && break
  case "${line}" in
    host=*) host="${line#host=}" ;;
    path=*) request_path="${line#path=}"; has_path=true ;;
  esac
done
# Configured per-host, but a mis-scoped config must not hand a github token to
# another forge.
case "${host}" in github.com|gist.github.com) : ;; *) exit 0 ;; esac

if [ "$has_path" = true ]; then
  owner="${request_path%%/*}"
  if [[ ! "$owner" =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,38}$ ]]; then
    echo "git-credential-openbao: invalid repository owner in path" >&2
    exit 0
  fi
fi

bao_addr="${BAO_ADDR:-${VAULT_ADDR:-}}"
[ -n "${bao_addr}" ] || die "BAO_ADDR is not set in the container environment"
role_id="${OPENBAO_APPROLE_SEMAPHORE_ROLE_ID:-}"
secret_id="${OPENBAO_APPROLE_SEMAPHORE_SECRET_ID:-}"
[ -n "$role_id" ] && [ -n "$secret_id" ] \
  || die "OPENBAO_APPROLE_SEMAPHORE_ROLE_ID / _SECRET_ID are not in the container environment"

# The shared CLI sends secret-zero on stdin, never argv — argv is readable by
# any other process in the container.
if ! bao_token="$(BAO_ADDR="$bao_addr" \
  BAO_APPROLE_ROLE_ID="$role_id" \
  BAO_APPROLE_SECRET_ID="$secret_id" \
  FLOW_LOCK_API_MAX_TIME=10 bao_approle login)"; then
  die "AppRole login failed"
fi
[ -n "${bao_token}" ] || die "AppRole login failed"

if [ "$has_path" = true ]; then
  # Keep this map aligned with openbao_github_read_permissions. The raw token
  # endpoint accepts the owner from Git's path while granting read access only.
  permissions='{"contents":"read","metadata":"read","pull_requests":"read","issues":"read","actions":"read","checks":"read","statuses":"read","security_events":"read","vulnerability_alerts":"read"}'
  request_body="$(jq -cn --arg org "$owner" --argjson permissions "$permissions" \
    '{org_name: $org, permissions: $permissions}')"
  bao_token_config="${bao_token//\\/\\\\}"
  bao_token_config="${bao_token_config//\"/\\\"}"

  if ! response="$(printf '%s' "$request_body" | curl -fsS --max-time 10 -X POST \
    --config <(printf 'header = "X-Vault-Token: %s"\n' "$bao_token_config") \
    -H 'Content-Type: application/json' --data-binary @- "${bao_addr%/}/v1/github/token" 2>/dev/null)"; then
    echo "git-credential-openbao: minting a GitHub installation token failed" >&2
    exit 0
  fi
  if ! gh_token="$(printf '%s' "$response" | jq -er '.data.token | select(type == "string" and length > 0)' 2>/dev/null)"; then
    echo "git-credential-openbao: minting a GitHub installation token failed" >&2
    exit 0
  fi
  case "$gh_token" in
    *$'\n'*|*$'\r'*)
      echo "git-credential-openbao: minting a GitHub installation token failed" >&2
      exit 0
      ;;
  esac
else
  # With no repository path, preserve the named read set for older callers.
  if ! gh_token="$(BAO_ADDR="$bao_addr" BAO_TOKEN="$bao_token" \
    BAO_APPROLE_API_MAX_TIME=10 bao_approle gh-token github read-dryvist-all)"; then
    die "minting a GitHub installation token failed"
  fi
  [ -n "${gh_token}" ] || die "minting a GitHub installation token failed"
fi

# The one and only place the token is emitted.
printf 'username=x-access-token\npassword=%s\n' "${gh_token}"
