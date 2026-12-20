#!/usr/bin/env bash
# Offline checks for the git credential helper: the request parser, the host
# gate, and both mint paths. Nothing here contacts OpenBao or GitHub.
#
# Usage: tests/git-credential-openbao.test.sh
set -euo pipefail

helper="$(cd "$(dirname "$0")/.." && pwd)/scripts/git-credential-openbao.sh"

# A non-`get` operation is a silent no-op: OpenBao is the store, so there is
# nothing to save and nothing to forget.
out="$(printf 'protocol=https\nhost=github.com\n\n' | "$helper" store)"
[ -z "$out" ] || { echo "FAIL: store produced output: $out" >&2; exit 1; }

# A request for another forge must fall through to the next helper without a
# token, even though this one is configured for github.com only.
out="$(printf 'protocol=https\nhost=example.invalid\n\n' | env BAO_ADDR=http://unused "$helper" get)"
[ -z "$out" ] || { echo "FAIL: non-github host produced output: $out" >&2; exit 1; }

# A missing address fails loudly rather than returning an empty credential:
# non-zero exit, a message naming the gap, and no password line.
set +e
out="$(printf 'protocol=https\nhost=github.com\n\n' | env -u BAO_ADDR -u VAULT_ADDR "$helper" get 2>&1)"
rc=$?
set -e
[ "$rc" -ne 0 ] || { echo "FAIL: missing BAO_ADDR exited 0" >&2; exit 1; }
case "$out" in *BAO_ADDR*) : ;; *) echo "FAIL: unclear message: $out" >&2; exit 1 ;; esac
case "$out" in *password=*) echo "FAIL: emitted a password line on failure" >&2; exit 1 ;; esac

# A github.com get logs in with the plane's pair and mints from the read-only
# set, through the shared AppRole CLI (stubbed here).
STUB_DIR="$(mktemp -d)"
trap 'rm -rf "$STUB_DIR"' EXIT
cat >"$STUB_DIR/curl" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$CURL_ARGS_FILE"
cat >"$CURL_BODY_FILE"
if [ "${CURL_FAIL:-}" = yes ]; then
  echo "synthetic curl diagnostic: ${CURL_SESSION}" >&2
  exit 7
fi
printf '{"data":{"token":"stub-github-token"}}'
STUB
cat >"$STUB_DIR/bao-approle" <<'STUB'
#!/usr/bin/env bash
case "$*" in
  login) [ "$BAO_APPROLE_ROLE_ID/$BAO_APPROLE_SECRET_ID" = plane-role/plane-secret ] && echo stub-login-token ;;
  "gh-token github read-dryvist-all") [ "$BAO_TOKEN" = stub-login-token ] && echo stub-github-token ;;
  *) exit 64 ;;
esac
STUB
chmod +x "$STUB_DIR/bao-approle" "$STUB_DIR/curl"
# Without a repository path, the helper keeps using the fixed named read set.
out="$(printf 'protocol=https\nhost=github.com\n\n' | env PATH="$STUB_DIR:$PATH" BAO_ADDR=https://openbao.invalid \
  OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret "$helper" get)"
[ "$out" = "$(printf 'username=x-access-token\npassword=stub-github-token')" ] \
  || { echo "FAIL: unexpected credentials: $out" >&2; exit 1; }

# A path-scoped request mints for its organization, passes the read map as
# JSON on stdin, and keeps both OpenBao and GitHub tokens out of curl argv.
read_permissions='{"contents":"read","metadata":"read","pull_requests":"read","issues":"read","actions":"read","checks":"read","statuses":"read","security_events":"read","vulnerability_alerts":"read"}'
CURL_ARGS_FILE="$STUB_DIR/curl-args"
CURL_BODY_FILE="$STUB_DIR/curl-body"
out="$(printf 'protocol=https\nhost=github.com\npath=jpe-ansible/some-repo.git\n\n' | env PATH="$STUB_DIR:$PATH" \
  BAO_ADDR=https://openbao.invalid OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role \
  OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret CURL_ARGS_FILE="$CURL_ARGS_FILE" \
  CURL_BODY_FILE="$CURL_BODY_FILE" "$helper" get)"
[ "$out" = "$(printf 'username=x-access-token\npassword=stub-github-token')" ] \
  || { echo "FAIL: unexpected path credentials: $out" >&2; exit 1; }
grep -Fqx 'POST' "$CURL_ARGS_FILE" \
  || { echo "FAIL: raw token request is not a POST" >&2; exit 1; }
grep -Fqx 'https://openbao.invalid/v1/github/token' "$CURL_ARGS_FILE" \
  || { echo "FAIL: raw token request used an unexpected endpoint" >&2; exit 1; }
jq -e --arg org jpe-ansible --argjson permissions "$read_permissions" \
  '.org_name == $org and .permissions == $permissions' "$CURL_BODY_FILE" >/dev/null \
  || { echo "FAIL: raw token request body is incorrect" >&2; exit 1; }
curl_args="$(cat "$CURL_ARGS_FILE")"
case "$curl_args" in
  *stub-login-token*|*stub-github-token*)
    echo "FAIL: a credential appears in curl arguments" >&2
    exit 1
    ;;
esac

# An invalid owner is rejected without output, before login or minting.
invalid_error="$STUB_DIR/invalid-error"
out="$(printf 'protocol=https\nhost=github.com\npath=-bad/x.git\n\n' | env PATH="$STUB_DIR:$PATH" \
  BAO_ADDR=https://openbao.invalid OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role \
  OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret "$helper" get 2>"$invalid_error")"
[ -z "$out" ] || { echo "FAIL: invalid owner produced credentials" >&2; exit 1; }
[ "$(wc -l <"$invalid_error" | tr -d ' ')" = 1 ] \
  || { echo "FAIL: invalid owner did not produce one stderr line" >&2; exit 1; }
case "$(cat "$invalid_error")" in
  *password=*|*stub-login-token*|*stub-github-token*)
    echo "FAIL: invalid owner error includes credential material" >&2
    exit 1
    ;;
esac

# A failed raw mint suppresses curl diagnostics, returns no credential, and
# emits one safe helper error line.
failed_error="$STUB_DIR/failed-error"
set +e
out="$(printf 'protocol=https\nhost=github.com\npath=jpe-ansible/some-repo.git\n\n' | env PATH="$STUB_DIR:$PATH" \
  BAO_ADDR=https://openbao.invalid OPENBAO_APPROLE_SEMAPHORE_ROLE_ID=plane-role \
  OPENBAO_APPROLE_SEMAPHORE_SECRET_ID=plane-secret CURL_ARGS_FILE="$CURL_ARGS_FILE" \
  CURL_BODY_FILE="$CURL_BODY_FILE" CURL_FAIL=yes CURL_SESSION=stub-login-token \
  "$helper" get 2>"$failed_error")"
rc=$?
set -e
[ "$rc" -eq 0 ] || { echo "FAIL: raw mint failure exited $rc" >&2; exit 1; }
[ -z "$out" ] || { echo "FAIL: raw mint failure produced credentials" >&2; exit 1; }
[ "$(wc -l <"$failed_error" | tr -d ' ')" = 1 ] \
  || { echo "FAIL: raw mint failure did not produce one stderr line" >&2; exit 1; }
case "$(cat "$failed_error")" in
  *stub-login-token*|*password=*)
    echo "FAIL: raw mint failure error includes credential material" >&2
    exit 1
    ;;
  *"minting a GitHub installation token failed"*) : ;;
  *) echo "FAIL: raw mint failure error is unclear" >&2; exit 1 ;;
esac

echo "git-credential-openbao: all checks passed"
