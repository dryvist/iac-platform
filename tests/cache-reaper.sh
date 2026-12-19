#!/usr/bin/env bash
# Runs one pass of the cache-reaper loop from compose/docker-compose.yml
# against a fixture tree and checks which directories it removes.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
compose_file="${CACHE_REAPER_COMPOSE:-$repo_root/compose/docker-compose.yml}"
root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT

# The loop body as committed, with compose's $$ escapes undone and the
# container mount points moved under the fixture root.
pass="$(sed -n '/^  cache-reaper:/,/^volumes:/p' "$compose_file" |
  sed -n '/while true; do/,/sleep 3600/{/while true; do/d;/sleep 3600/d;p;}' |
  sed -e 's/\$\$/$/g' -e "s#/runner/#$root/runner/#g" -e "s#/plugins/#$root/plugins/#g")"
if [ -z "$pass" ]; then
  echo 'FAIL: no cache-reaper loop body found in compose' >&2
  exit 1
fi

mk() { mkdir -p "$(dirname "$1")"; : >"$1"; }

tmp="$root/runner/tmp/project_1"
hash=0123456789abcdef0123456789abcdef
mk "$tmp/repository_1_template_6_main_$hash/.git/FETCH_HEAD"
mk "$tmp/repository_1_template_6_main_$hash/site.yml"
mk "$tmp/repository_1_template_7_main_$hash/.git/FETCH_HEAD"
mk "$tmp/repository_1_template_7_main_$hash/roles/a/tasks/main.yml"
mk "$tmp/repository_1_template_7_home/tmp/.keep"
mk "$tmp/repository_1_template_7_inventory_2/.git/FETCH_HEAD"
mk "$tmp/repository_1_template_8_inventory_2/.git/FETCH_HEAD"
mk "$tmp/repository_1_template_9/.git/FETCH_HEAD"
mkdir -p "$root/runner/tmp/project_2" "$root/runner/ansible-cache/collections"
mk "$root/runner/ansible-cache/collections/old.txt"

plugins="$root/plugins/registry.opentofu.org/hashicorp"
mk "$plugins/aws/6.1.0/linux_amd64/terraform-provider-aws"
mk "$plugins/aws/6.2.0/linux_amd64/terraform-provider-aws"
mk "$plugins/vault/5.1.0/linux_amd64/terraform-provider-vault"

# Everything starts 30 days old; then single files get the times under test.
find "$root" -exec touch -d '30 days ago' {} +
touch -d '1 day ago' "$tmp/repository_1_template_7_main_$hash/.git/FETCH_HEAD"
touch -d '6 days ago' "$tmp/repository_1_template_7_inventory_2/.git/FETCH_HEAD"
touch -d '8 days ago' "$tmp/repository_1_template_8_inventory_2/.git/FETCH_HEAD"
touch -m -d '60 days ago' "$plugins"/*/*/linux_amd64/*
touch -a -d '20 days ago' "$plugins/aws/6.1.0/linux_amd64/terraform-provider-aws"
touch -a -d '1 day ago' "$plugins/aws/6.2.0/linux_amd64/terraform-provider-aws"
touch -a -d '13 days ago' "$plugins/vault/5.1.0/linux_amd64/terraform-provider-vault"

bash -c "$pass"

fail=0
gone() { [ ! -e "$1" ] || { echo "FAIL: should be removed: ${1#"$root"/}" >&2; fail=1; }; }
kept() { [ -e "$1" ] || { echo "FAIL: should be kept: ${1#"$root"/}" >&2; fail=1; }; }

gone "$tmp/repository_1_template_6_main_$hash"
kept "$tmp/repository_1_template_7_main_$hash/roles/a/tasks/main.yml"
kept "$tmp/repository_1_template_7_home/tmp/.keep"
kept "$tmp/repository_1_template_7_inventory_2/.git/FETCH_HEAD"
gone "$tmp/repository_1_template_8_inventory_2"
gone "$tmp/repository_1_template_9"
kept "$root/runner/tmp/project_2"
kept "$root/runner/ansible-cache/collections/old.txt"
gone "$plugins/aws/6.1.0"
kept "$plugins/aws/6.2.0/linux_amd64/terraform-provider-aws"
kept "$plugins/vault/5.1.0/linux_amd64/terraform-provider-vault"

[ "$fail" -eq 0 ] || exit 1
echo 'cache-reaper: all checks passed'
