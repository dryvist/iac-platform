#!/usr/bin/env bash
# Covers how scripts/semaphore-run-ansible.sh starts a run: which commit it
# deploys, and which collections it installs again. Stubs only, no network.
set -uo pipefail

WRAPPER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/scripts/semaphore-run-ansible.sh"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
FAIL=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.test
export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.test
export GALAXY_LOG="$T/galaxy.log" SEEN="$T/seen" ORIGIN_WORK="$T/author"

report() { # name passed(0/1)
  if [ "$2" -eq 0 ]; then echo "ok   $1"; else echo "FAIL $1"; FAIL=1; fi
}

mkdir -p "$T/bin"
# Logs its arguments, fills the -p directory, and merges to origin if asked to.
cat >"$T/bin/ansible-galaxy" <<'STUB'
#!/usr/bin/env bash
[ "$1" = collection ] || exit 0
printf '%s\n' "$*" >>"$GALAXY_LOG"
[ "$3" != -r ] || sed 's/^/file: /' "$4" >>"$GALAXY_LOG"
while [ "$#" -gt 0 ]; do [ "$1" = -p ] && mkdir -p "$2/ansible_collections"; shift; done
if [ -n "${MERGE_DURING_INSTALL:-}" ]; then
  git -C "$ORIGIN_WORK" commit --quiet --allow-empty -m later && git -C "$ORIGIN_WORK" push --quiet origin main
fi
exit 0
STUB
cat >"$T/runner.sh" <<'STUB'
#!/usr/bin/env bash
printf '%s %s %s\n' "$(git rev-parse HEAD)" "${ALLOW_STALE_CHECKOUT:-unset}" "$ANSIBLE_COLLECTIONS_PATH" >"$SEEN"
printf 'PLAY RECAP *****\nweb-01 : ok=1 changed=0 unreachable=0 failed=0\n'
STUB
chmod +x "$T/bin/ansible-galaxy" "$T/runner.sh"

git init --quiet --bare -b main "$T/origin.git"
git clone --quiet "$T/origin.git" "$ORIGIN_WORK" 2>/dev/null
cat >"$ORIGIN_WORK/requirements.yml" <<'REQ'
collections:
  - name: community.general
    version: "14.1.0"
  - name: community.unquoted
    version: 7.1
  - name: https://example.test/pinned.git
    type: git
    version: 0123456789abcdef0123456789abcdef01234567 # 1.2.3
  - name: https://example.test/shared.git
    type: git
    version: v5
  - name: https://example.test/shared-tag.git
    type: git
    version: 1.2.3
roles:
  - name: example.role
    version: "1.0.0"
REQ
git -C "$ORIGIN_WORK" checkout --quiet -B main
git -C "$ORIGIN_WORK" add requirements.yml
git -C "$ORIGIN_WORK" commit --quiet -m first
git -C "$ORIGIN_WORK" push --quiet origin main
git clone --quiet "$T/origin.git" "$T/checkout"

run() { # the caller sets MERGE_DURING_INSTALL
  rm -f "$SEEN"
  : >"$GALAXY_LOG"
  (cd "$T/checkout" && env -u BAO_ADDR -u ALLOW_STALE_CHECKOUT PATH="$T/bin:$PATH" \
    ANSIBLE_COLLECTIONS_PATH="$T/shared" bash "$WRAPPER" "$T/runner.sh") >"$T/out" 2>&1
}

git -C "$ORIGIN_WORK" commit --quiet --allow-empty -m newer
git -C "$ORIGIN_WORK" push --quiet origin main
newest="$(git -C "$ORIGIN_WORK" rev-parse HEAD)"
MERGE_DURING_INSTALL=1 run; rc=$?
read -r sha stale path <"$SEEN"
passed=1; [ "$rc" -eq 0 ] && [ "$sha" = "$newest" ] && [ "$stale" = 1 ] && passed=0
report "a run deploys the newest commit at its start, and a merge during the install does not stop it" "$passed"

stored="$(sed -n '2,/^collection/p' "$GALAXY_LOG")"
passed=1
[[ "$stored" == *community.general*14.1.0*community.unquoted*7.1*pinned.git*0123456789abcdef0123456789abcdef01234567* ]] \
  && [[ "$stored" != *shared.git* && "$stored" != *shared-tag.git* && "$stored" != *example.role* ]] \
  && [[ "$path" == *":$T/shared-by-pins/"*":$T/shared" ]] && passed=0
report "Galaxy versions and git commits go into a store behind the private directory; git tags and roles do not" "$passed"

run
[ "$(grep -vc '^file: ' "$GALAXY_LOG")" = 1 ] && grep -q 'example.test/shared.git' "$GALAXY_LOG" \
  && ! grep -q 'example.test/pinned.git\|0123456789abcdef' "$GALAXY_LOG"
report "a second run with the same pins installs only what can have moved" $?

echo edited >>"$T/checkout/requirements.yml"
run; rc=$?
[ "$rc" -ne 0 ] && [ ! -e "$SEEN" ]
report "a checkout with tracked edits runs nothing" $?
git -C "$T/checkout" checkout --quiet requirements.yml

git -C "$T/checkout" commit --quiet --allow-empty -m local
run; rc=$?
[ "$rc" -ne 0 ] && [ ! -e "$SEEN" ]
report "a checkout with a local commit runs nothing" $?

# Semaphore hands a task only the variables on this list, so the store above
# exists in a real run only if the runner names the path here.
sed -n "/^  semaphore-runner:/,/^  [a-z]/p" "$(dirname "$WRAPPER")/../compose/docker-compose.yml" \
  | grep -A 2 "SEMAPHORE_FORWARDED_ENV_VARS:" | grep -q "\"ANSIBLE_COLLECTIONS_PATH\""
report "the Semaphore runner passes the collections path to its tasks" $?

exit "$FAIL"
