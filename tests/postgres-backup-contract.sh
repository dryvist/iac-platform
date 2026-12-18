#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
compose_file="$repo_root/compose/docker-compose.yml"
backup_service="$(sed -n '/^  postgres-backup:/,/^  semaphore:/p' "$compose_file" | sed '$d')"
compose_dollar="\$\$"
partial_ref="\"${compose_dollar}partial\""
archive_ref="\"/backups/pg_dumpall-${compose_dollar}(date +%F).sql.gz\""

assert_contains() {
  local expected="$1"
  if ! grep -Fq -- "$expected" <<<"$backup_service"; then
    printf 'FAIL: postgres-backup is missing: %s\n' "$expected" >&2
    exit 1
  fi
}

line_number() {
  grep -nF -- "$1" <<<"$backup_service" | head -n 1 | cut -d: -f1
}

assert_contains 'entrypoint: ["/bin/bash", "-c"]'
assert_contains 'set -o pipefail'
assert_contains "if pg_dumpall | gzip > $partial_ref && mv $partial_ref $archive_ref; then"
assert_contains "touch /backups/.dumped-${compose_dollar}(date +%F)"
assert_contains "rm -f $partial_ref"
assert_contains 'ls -1t /backups/pg_dumpall-*.sql.gz | tail -n +15 | xargs -r rm -f'
assert_contains 'rm -f /backups/pg_dumpall-*.sql'
assert_contains 'ls -1t /backups/.dumped-* | tail -n +15 | xargs -r rm -f'

publish_line="$(line_number "if pg_dumpall | gzip > $partial_ref && mv $partial_ref $archive_ref; then")"
marker_line="$(line_number "touch /backups/.dumped-${compose_dollar}(date +%F)")"
if (( publish_line >= marker_line )); then
  echo 'FAIL: backup must finish its compressed pipeline, publish the dump, then touch its marker' >&2
  exit 1
fi

echo 'postgres-backup-contract: all checks passed'
