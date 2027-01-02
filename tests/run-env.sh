#!/usr/bin/env bash
# Covers the path the deploy takes to reach the values the run-environment
# documents own: openbao-exec-env.sh exports them, and deploy.sh refuses when a
# required name came back absent. No network and no docker — `curl` is stubbed
# on PATH, so every case here is the real script reading a canned KV response.
#
# Usage: tests/run-env.sh   (exit 0 = all cases pass)
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXEC_ENV="$REPO_ROOT/scripts/openbao-exec-env.sh"
STUB_DIR="$(mktemp -d)"
trap 'rm -rf "$STUB_DIR"' EXIT
FAIL=0

# A curl that answers the KV v2 read from a file named for the mount, so a case
# can make one mount carry a value and the others not carry it.
cat >"$STUB_DIR/curl" <<'STUB'
#!/usr/bin/env bash
url=""
for a in "$@"; do case "$a" in http*) url="$a" ;; esac; done
mount="${url#*/v1/}"; mount="${mount%%/*}"
body="$STUB_KV_DIR/$mount.json"
[ -f "$body" ] || exit 22   # curl -f's exit code for a 4xx, i.e. no such document
cat "$body"
STUB
# The shared AppRole CLI: records the pair it was handed and prints a token.
cat >"$STUB_DIR/bao-approle" <<'STUB'
#!/usr/bin/env bash
[ "$1" = login ] || exit 64
jq -nc '{role_id: env.BAO_APPROLE_ROLE_ID, secret_id: env.BAO_APPROLE_SECRET_ID}' >"$STUB_KV_DIR/login-body.json"
echo stub-login-token
STUB
chmod +x "$STUB_DIR/curl" "$STUB_DIR/bao-approle"
export STUB_KV_DIR="$STUB_DIR/kv"
mkdir -p "$STUB_KV_DIR"
PATH="$STUB_DIR:$PATH"
export PATH

# Every mount empty unless a case writes one.
for m in config secret secrets-external; do
  printf '{"data":{"data":{}}}' >"$STUB_KV_DIR/$m.json"
done

check() { # name expected-status expected-substring-in-output cmd...
  local name="$1" want_rc="$2" want_txt="$3"
  shift 3
  local out rc
  out="$("$@" 2>&1)"
  rc=$?
  if [ "$rc" != "$want_rc" ]; then
    echo "FAIL $name (exit $rc, wanted $want_rc)"
    echo "     ${out//$'\n'/$'\n'     }"
    FAIL=1
    return
  fi
  if [ -n "$want_txt" ] && [[ "$out" != *"$want_txt"* ]]; then
    echo "FAIL $name (output did not mention '$want_txt')"
    echo "     ${out//$'\n'/$'\n'     }"
    FAIL=1
    return
  fi
  echo "ok   $name"
}

echo "== openbao-exec-env.sh =="
export BAO_ADDR="https://openbao.invalid" BAO_TOKEN="stub-token"

# A required name is carried by exactly one mount and reaches the exec'd command.
printf '{"data":{"data":{"SPLUNK_HEC_TOKEN":"from-the-store"}}}' >"$STUB_KV_DIR/secret.json"
check "exports a value from the mount that carries it" 0 "from-the-store" \
  "$EXEC_ENV" secret/platform/ansible/env -- printenv SPLUNK_HEC_TOKEN

# The store wins over whatever the ambient environment happened to carry.
check "store value overrides the ambient environment" 0 "from-the-store" \
  env SPLUNK_HEC_TOKEN=from-the-ambient-environment \
  "$EXEC_ENV" secret/platform/ansible/env -- printenv SPLUNK_HEC_TOKEN

# A document that cannot be read is a hard failure, never an empty export.
check "unreadable document fails loudly" 1 "read of nosuchmount/platform/ansible/env failed" \
  "$EXEC_ENV" nosuchmount/platform/ansible/env -- true

check "missing address fails loudly" 1 "BAO_ADDR" \
  env -u BAO_ADDR "$EXEC_ENV" secret/platform/ansible/env -- true

check "missing token fails loudly" 1 "set BAO_TOKEN" \
  env -u BAO_TOKEN -u VAULT_TOKEN "$EXEC_ENV" secret/platform/ansible/env -- true

# No ambient token: the plane's own pair is what logs in, even when the shared
# ansible pair is also present.
check "logs in with the execution plane's pair when both pairs are present" 0 "stub-login-token" \
  env -u BAO_TOKEN -u VAULT_TOKEN \
  OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret \
  OPENBAO_APPROLE_ANSIBLE_ROLE_ID=shared-role OPENBAO_APPROLE_ANSIBLE_SECRET_ID=shared-secret \
  "$EXEC_ENV" secret/platform/ansible/env -- printenv BAO_TOKEN
check "  ...and the login body names the plane's role" 0 "" \
  grep -q '"role_id":"plane-role"' "$STUB_KV_DIR/login-body.json"

check "falls back to the shared pair when the plane's is absent" 0 "stub-login-token" \
  env -u BAO_TOKEN -u VAULT_TOKEN \
  OPENBAO_APPROLE_ANSIBLE_ROLE_ID=shared-role OPENBAO_APPROLE_ANSIBLE_SECRET_ID=shared-secret \
  "$EXEC_ENV" secret/platform/ansible/env -- printenv BAO_TOKEN
check "  ...and the login body names the shared role" 0 "" \
  grep -q '"role_id":"shared-role"' "$STUB_KV_DIR/login-body.json"

echo "== deploy.sh --inner required-name guard =="
# Everything the guards ahead of the AppRole-pair guard demand, so a failure
# below is the guard under test and not one of its predecessors.
prereqs=(
  DEX_GITHUB_CLIENT_ID=id DEX_GITHUB_CLIENT_SECRET=secret
  TK_DYNAMIC_CREDENTIAL_PUBLIC_KEY=pub TK_DYNAMIC_CREDENTIAL_PRIVATE_KEY=priv
  DEX_GITHUB_ORG=org DEX_GITHUB_TEAM=team DEX_AUTHELIA_CLIENT_ID=client
  SEMAPHORE_OIDC_CLIENT_SECRET=sem DEX_AUTHELIA_CLIENT_SECRET=dex
  OPENBAO_TERRAKUBE_NETWORK_WORKSPACE=net OPENBAO_TERRAKUBE_AWS_WORKSPACE=aws
  MEDIA_STACK_REPO_URL=https://example.invalid/media-stack.git
)

# The plane's own pair is the only thing a run cannot fetch for itself, so a
# deploy without it refuses before it touches the host.
check "refuses when the plane's AppRole pair is absent" 1 \
  "OPENBAO_APPROLE_SEMAPHORE_ROLE_ID missing" \
  env -u DEPLOY_HOST -u OPENBAO_APPROLE_SEMAPHORE_ROLE_ID -u OPENBAO_APPROLE_SEMAPHORE_SECRET_ID \
  "${prereqs[@]}" \
  bash "$REPO_ROOT/scripts/deploy.sh" --inner

# With every name present the guards pass and the deploy moves on to the next
# one — DEPLOY_HOST — rather than exiting 0 having deployed nothing.
check "proceeds past the guards when every name is present" 1 "DEPLOY_HOST missing" \
  env -u DEPLOY_HOST "${prereqs[@]}" \
  OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret \
  bash "$REPO_ROOT/scripts/deploy.sh" --inner

# The first-entry argument parser refuses anything but no argument or
# --restart SERVICE, before any OpenBao or docker call.
check "refuses an unknown option" 2 "usage: deploy.sh" \
  bash "$REPO_ROOT/scripts/deploy.sh" --bogus
check "--restart requires a service name" 2 "usage: deploy.sh" \
  bash "$REPO_ROOT/scripts/deploy.sh" --restart

# The restart path sits behind the same guards as a full deploy.
check "--restart passes the same guards before recreating" 1 "DEPLOY_HOST missing" \
  env -u DEPLOY_HOST "${prereqs[@]}" \
  OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret \
  bash "$REPO_ROOT/scripts/deploy.sh" --inner terrakube-executor-1

# The deploy reads the stack's own two paths and nothing else: no
# run-environment document is in its exec chain.
check "the exec chain reads only the stack's own paths" 0 "" \
  bash -c "! grep -q 'platform/ansible/env' \"\$1\"" _ "$REPO_ROOT/scripts/deploy.sh"

# A restart rebuilds a locally built service rather than pulling the
# upstream image of the same tag.
check "the restart path rebuilds a locally built service" 0 "" \
  bash -c "grep -q -- 'up -d --force-recreate --no-deps --build' \"\$1\"" _ "$REPO_ROOT/scripts/deploy.sh"

# The environment PUT reads its body from a pipe. An `exec -i` without one would
# drain the project loop's stdin, so only the first project would sync.
check "the environment PUT takes its payload on stdin" 0 "" \
  grep -q 'printf .%s. "[$]payload" | docker --host "[$]host" exec -i semaphore curl' "$REPO_ROOT/scripts/deploy.sh"

# compose/.env holds site values only. A copy of the repo keeps the case away
# from any real compose/.env in this checkout.
fake_repo="$STUB_DIR/repo"
mkdir -p "$fake_repo/compose"
cp -R "$REPO_ROOT/scripts" "$fake_repo/"
cp "$REPO_ROOT/compose/.env.example" "$fake_repo/compose/"
for case in "SEMAPHORE_VERSION=v0.0.1:an image pin" "DOMAIN=example.test:a real-domain value"; do
  printf '%s\n' "${case%%:*}" >"$fake_repo/compose/.env"
  check "refuses ${case#*:} in compose/.env" 1 "${case%%=*} must not be set" \
    env -u DEPLOY_HOST "${prereqs[@]}" \
    OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret \
    bash "$fake_repo/scripts/deploy.sh" --inner
done
printf 'DEX_GITHUB_ORG=org\n' >"$fake_repo/compose/.env"
check "accepts site values in compose/.env" 1 "DEPLOY_HOST missing" \
  env -u DEPLOY_HOST "${prereqs[@]}" \
  OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret \
  bash "$fake_repo/scripts/deploy.sh" --inner

# Compose loads the tracked defaults first, then the site file when there is one.
cat >"$STUB_DIR/docker" <<'STUB'
#!/usr/bin/env bash
[[ $* != *"config --services" ]] || echo semaphore
[[ $* != *" up -d "* ]] || printf '%s\n' "$@" | sed -n 's#^.*/compose/#env-file: #p' | paste -sd, -
STUB
chmod +x "$STUB_DIR/docker"
for want in "env-file: .env.example,env-file: .env" "env-file: .env.example"; do
  check "compose gets '$want'" 0 "$want
Recreated" \
    env DEPLOY_HOST=ssh://host.invalid "${prereqs[@]}" \
    OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret \
    bash "$fake_repo/scripts/deploy.sh" --inner semaphore
  rm -f "$fake_repo/compose/.env"
done

exit "$FAIL"
