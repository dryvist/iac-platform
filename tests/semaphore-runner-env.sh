#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
wrapper="$repo_root/scripts/semaphore-run-ansible.sh"
test_dir="$(mktemp -d)"
trap 'rm -rf "$test_dir"' EXIT
mkdir -p "$test_dir/bin"

cat >"$test_dir/bin/setsid" <<'SETSID'
#!/usr/bin/env bash
exec "$@"
SETSID
cat >"$test_dir/bin/nix" <<'NIX'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$STUB_ARGS"
{
  printf 'RUN_ANSIBLE_CHECKOUT_GUARD=%s\n' "${RUN_ANSIBLE_CHECKOUT_GUARD-}"
  if [ "${RUN_ANSIBLE_PIN_FILE+x}" ]; then
    printf 'RUN_ANSIBLE_PIN_FILE=%s\n' "$RUN_ANSIBLE_PIN_FILE"
  else
    printf 'RUN_ANSIBLE_PIN_FILE=unset\n'
  fi
} >"$STUB_ENV"
printf 'PLAY RECAP *****\nexample-host : ok=1 changed=0 unreachable=0 failed=0\n'
NIX
chmod +x "$test_dir/bin/setsid" "$test_dir/bin/nix"

if ! (
  cd "$test_dir"
  env -u BAO_ADDR RUN_ANSIBLE_PIN_FILE=ambient RUN_ANSIBLE_CHECKOUT_GUARD=0 \
    PATH="$test_dir/bin:$PATH" STUB_ARGS="$test_dir/args" STUB_ENV="$test_dir/env" \
    bash "$wrapper" env -u RUN_ANSIBLE_PIN_FILE RUN_ANSIBLE_CHECKOUT_GUARD=1 \
    nix run "git+https://github.com/jpe-ansible/homelab-contracts?ref=refs/tags/v5&shallow=1#run-ansible" \
    -- playbooks/site.yml --limit example_group,localhost
) >"$test_dir/output" 2>&1; then
  cat "$test_dir/output"
  exit 1
fi

cat >"$test_dir/expected-args" <<'EXPECTED_ARGS'
run
git+https://github.com/jpe-ansible/homelab-contracts?ref=refs/tags/v5&shallow=1#run-ansible
--
playbooks/site.yml
--limit
example_group,localhost
EXPECTED_ARGS
cat >"$test_dir/expected-env" <<'EXPECTED_ENV'
RUN_ANSIBLE_CHECKOUT_GUARD=1
RUN_ANSIBLE_PIN_FILE=unset
EXPECTED_ENV

if ! diff -u "$test_dir/expected-args" "$test_dir/args" \
  || ! diff -u "$test_dir/expected-env" "$test_dir/env"; then
  cat "$test_dir/output"
  exit 1
fi

echo "ok   env runner assignments reach Nix and stay out of the survey parser"
