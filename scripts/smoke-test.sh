#!/usr/bin/env bash
# Post-deploy smoke test. HTTP health checks use FQDNs behind the wildcard
# cert — if one fails on TLS or DNS, the tofu-proxmox ingress rows/apply are
# the first suspects. The private-store check runs from Compose against
# terrakube-storage; see runbook.md "RustFS compatibility" for failures.
# OpenBao OIDC and Terrakube workload-identity discovery are also checked
# explicitly below.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOMAIN="${DOMAIN:?run under openbao-exec-env (real domain never committed)}"
FAIL=0

check() { # name url expected-code-regex
  local code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$2" || echo "000")
  if [[ "$code" =~ $3 ]]; then
    echo "ok   $1 ($code)"
  else
    echo "FAIL $1 ($code, wanted $3) — $2"
    FAIL=1
  fi
}

echo "== Ingress / TLS / service health =="
check "terrakube UI"        "https://terrakube.${DOMAIN}/"                          '^(200|301|302)$'
check "terrakube API"       "https://terrakube-api.${DOMAIN}/actuator/health"       '^200$'
check "terrakube registry"  "https://terrakube-registry.${DOMAIN}/actuator/health"  '^200$'
check "dex discovery"       "https://terrakube-dex.${DOMAIN}/dex/.well-known/openid-configuration" '^200$'
check "workload discovery"  "https://terrakube-api.${DOMAIN}/.well-known/openid-configuration" '^200$'
check "workload JWKS"       "https://terrakube-api.${DOMAIN}/.well-known/jwks"       '^200$'
check "OpenBao OIDC"        "${OPENBAO_OIDC_ISSUER:?missing OpenBao OIDC issuer}/.well-known/openid-configuration" '^200$'
check "semaphore"           "https://semaphore.${DOMAIN}/api/ping"                  '^200$'

echo "== Terrakube private store — write/read/delete roundtrip =="
# Uses the same credentials the executor uses, from OpenBao; run under:
#   \
#     scripts/openbao-exec-env.sh secret/platform/terrakube/main -- scripts/smoke-test.sh
if [[ -n "${TK_OUTPUT_ACCESS_KEY:-}" ]]; then
  compose=(docker --host "${DEPLOY_HOST:?DEPLOY_HOST missing from OpenBao}" compose
    --project-name iac-platform
    --project-directory "$REPO_ROOT/compose"
    --env-file "$REPO_ROOT/compose/.env.example"
    --env-file "$REPO_ROOT/compose/.env")
  if "${compose[@]}" run --rm --no-deps -T -i \
    -e TK_OUTPUT_ENDPOINT \
    -e TK_OUTPUT_ACCESS_KEY \
    -e TK_OUTPUT_SECRET_KEY \
    --entrypoint /bin/sh terrakube-storage-init -e <<'PRIVATE_STORE_SMOKE'
      : "${TK_OUTPUT_ENDPOINT:?TK_OUTPUT_ENDPOINT missing from OpenBao}"
      : "${TK_OUTPUT_ACCESS_KEY:?TK_OUTPUT_ACCESS_KEY missing from OpenBao}"
      : "${TK_OUTPUT_SECRET_KEY:?TK_OUTPUT_SECRET_KEY missing from OpenBao}"
      : "${TK_OUTPUT_BUCKET_NAME:?TK_OUTPUT_BUCKET_NAME missing from Compose env}"
      : "${TK_OUTPUT_BUCKET_REGION:?TK_OUTPUT_BUCKET_REGION missing from Compose env}"
      rc alias set local "$TK_OUTPUT_ENDPOINT" "$TK_OUTPUT_ACCESS_KEY" "$TK_OUTPUT_SECRET_KEY" \
        --region "$TK_OUTPUT_BUCKET_REGION" --bucket-lookup path
      probe="smoke-test-$(date +%s)"
      object="local/${TK_OUTPUT_BUCKET_NAME}/${probe}"
      if printf "%s" "terrakube-smoke" | rc pipe "$object" \
        && actual="$(rc cat "$object")" \
        && [ "$actual" = "terrakube-smoke" ]; then
        rc rm "$object"
      else
        rc rm "$object" >/dev/null 2>&1 || true
        echo "S3 write/read/delete via the private store failed." >&2
        exit 1
      fi
PRIVATE_STORE_SMOKE
  then
    echo "ok   S3 write/read/delete via the private store"
  else
    echo "FAIL S3 write/read/delete via the private store"
    FAIL=1
  fi
else
  echo "skip S3 roundtrip (no TK_OUTPUT_* in env — run under openbao-exec-env)"
fi

exit $FAIL
