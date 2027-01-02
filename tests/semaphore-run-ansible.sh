#!/usr/bin/env bash
# Covers the runtime argument, PLAY RECAP, collection isolation and task rail
# rules in scripts/semaphore-run-ansible.sh with a stub runner. No network:
# BAO_ADDR is unset so the run-environment re-exec is skipped, and the stub cwd
# carries no requirements.yml.
#
# Usage: tests/semaphore-run-ansible.sh   (exit 0 = all cases pass)
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WRAPPER="$REPO_ROOT/scripts/semaphore-run-ansible.sh"
STUB_DIR="$(mktemp -d)"
trap 'rm -rf "$STUB_DIR"' EXIT
STUB_ARGS="$STUB_DIR/args"
export STUB_ARGS
FAIL=0

# A runner that ignores its arguments and prints the recap in $STUB_RECAP.
cat >"$STUB_DIR/run-ansible.sh" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$STUB_ARGS"
printf 'PLAY RECAP *****\n%b\n' "$STUB_RECAP"
STUB
chmod +x "$STUB_DIR/run-ansible.sh"

check() { # name expected-status recap wrapper-args...
  local name="$1" want_rc="$2" recap="$3"
  shift 3
  local rc
  (cd "$STUB_DIR" && env -u BAO_ADDR STUB_RECAP="$recap" bash "$WRAPPER" ./run-ansible.sh "$@") >/dev/null 2>&1
  rc=$?
  if [ "$rc" != "$want_rc" ]; then
    echo "FAIL $name (exit $rc, wanted $want_rc)"
    FAIL=1
    return
  fi
  echo "ok   $name"
}

expect_args() { # name expected-args...
  local name="$1"
  shift
  printf '%s\n' "$@" >"$STUB_DIR/expected-args"
  if diff -u "$STUB_DIR/expected-args" "$STUB_ARGS" >/dev/null; then
    echo "ok   $name"
  else
    echo "FAIL $name"
    diff -u "$STUB_DIR/expected-args" "$STUB_ARGS"
    FAIL=1
  fi
}

real='localhost : ok=3 changed=0 unreachable=0 failed=0\nweb-01 : ok=9 changed=1 unreachable=0 failed=0'
only_local='localhost : ok=3 changed=0 unreachable=0 failed=0'

DOC_LOG="$STUB_DIR/env-docs"
cat >"$STUB_DIR/openbao-exec-env.sh" <<'ENV_STUB'
#!/usr/bin/env bash
printf '%s\n' "$1" >>"$DOC_LOG"
shift 2
exec "$@"
ENV_STUB
chmod +x "$STUB_DIR/openbao-exec-env.sh"

check_env_docs() { # name expected-docs wrapper-args...
  local name="$1" want_docs="$2" got_docs rc
  shift 2
  : >"$DOC_LOG"
  (cd "$STUB_DIR" && env -u SEMAPHORE_RUN_ENV_LOADED -u BAO_TOKEN -u VAULT_TOKEN \
    BAO_ADDR=https://openbao.invalid DOC_LOG="$DOC_LOG" PATH="$STUB_DIR:$PATH" \
    STUB_RECAP="$real" bash "$WRAPPER" --rail-sec=0 ./run-ansible.sh "$@") >/dev/null 2>&1
  rc=$?
  got_docs="$(cat "$DOC_LOG")"
  if [ "$rc" != 2 ] || [ "$got_docs" != "$want_docs" ]; then
    echo "FAIL $name (exit $rc; loaded docs: ${got_docs//$'\n'/, })"
    FAIL=1
    return
  fi
  echo "ok   $name"
}

check_env_docs "regular playbooks select all run-environment documents" \
  $'config/platform/ansible/env\nsecret/platform/ansible/env\nsecrets-external/platform/ansible/env' \
  playbooks/site.yml
check_env_docs "the AppRole bounds verifier omits host credentials" \
  $'config/platform/ansible/env\nsecrets-external/platform/ansible/env' \
  playbooks/verify-approle-ttls.yml

echo "== semaphore-run-ansible.sh recap rules =="
check "a real host in the recap passes" 0 "$real" playbooks/site.yml --limit web_group,localhost
check "a failed host fails" 1 'web-01 : ok=2 changed=0 unreachable=0 failed=1' playbooks/site.yml --limit web_group,localhost
check "an unreachable host fails" 1 'web-01 : ok=0 changed=0 unreachable=1 failed=0' playbooks/site.yml --limit web_group,localhost
check "no recap at all fails" 1 '' playbooks/site.yml --limit web_group,localhost
check "localhost-only recap fails when hosts were asked for" 1 "$only_local" playbooks/site.yml --limit web_group,localhost
check "localhost-only recap fails when no limit was given" 1 "$only_local" playbooks/site.yml
check "localhost-only recap passes when the limit is exactly localhost" 0 "$only_local" playbooks/report.yml --limit localhost
check "  ...also in --limit=localhost form" 0 "$only_local" playbooks/report.yml --limit=localhost
check "profile survey value is passed as an Ansible extra var" 0 "$real" playbooks/site.yml --limit web_group,localhost llm_active_profile=qwen4-35b-a3b-ud-q6-k-xl
cat >"$STUB_DIR/expected-args" <<'EXPECTED'
playbooks/site.yml
--limit
web_group,localhost
--extra-vars
llm_active_profile=qwen4-35b-a3b-ud-q6-k-xl
EXPECTED
if diff -u "$STUB_DIR/expected-args" "$STUB_ARGS" >/dev/null; then
  echo "ok   profile survey value uses the expected extra var"
else
  echo "FAIL profile survey value uses the expected extra var"
  diff -u "$STUB_DIR/expected-args" "$STUB_ARGS"
  FAIL=1
fi
check "plain survey value is passed as one JSON extra var" 0 "$real" playbooks/site.yml guest_power_type=qemu
expect_args "plain survey value uses one JSON extra var" playbooks/site.yml --extra-vars '{"guest_power_type":"qemu"}'
check "blank survey value is passed as an empty string" 0 "$real" playbooks/site.yml optional_value=
expect_args "blank survey value is preserved" playbooks/site.yml --extra-vars '{"optional_value":""}'
check "survey value preserves spaces, quotes, and equals" 0 "$real" playbooks/site.yml 'survey_note=manual "operator" action = retry'
expect_args "survey value is JSON-escaped without changing content" playbooks/site.yml --extra-vars '{"survey_note":"manual \"operator\" action = retry"}'
check "values after extra-vars and limit options pass through untouched" 0 "$real" playbooks/site.yml -e foo=bar --limit a,b
expect_args "values after extra-vars and limit options stay positional" playbooks/site.yml -e foo=bar --limit a,b
check "long option equals arguments pass through untouched" 0 "$real" playbooks/site.yml --tags=site,guest
expect_args "long option equals arguments stay positional" playbooks/site.yml --tags=site,guest
check "invalid profile survey value fails" 2 "$real" playbooks/site.yml --limit web_group,localhost llm_active_profile=unknown

# The catalog in jpe-opentofu/tf-semaphore tests its survey definitions against
# the wrapper. Exercise the runtime selectors here with independent test values.
for profile in small qwen4-35b-a3b-ud-q6-k-xl max; do
  check "profile $profile is accepted with the serving and router tags and limit" 0 "$real" \
    playbooks/site.yml --tags llm_gpu_serving,llm_router --limit llm_gpu_group,llm_router_group,localhost --diff "llm_active_profile=$profile"
  expect_args "profile $profile reaches Ansible as an extra var beside the tags and limit" \
    playbooks/site.yml --tags llm_gpu_serving,llm_router --limit llm_gpu_group,llm_router_group,localhost --diff \
    --extra-vars "llm_active_profile=$profile"

  check "GPU profile $profile is accepted with the GPU serving tag and limit" 0 "$real" \
    playbooks/site.yml --tags llm_gpu_serving --limit llm_gpu_group,localhost --diff "llm_active_profile=$profile"
  expect_args "GPU profile $profile reaches Ansible with the GPU tag and limit" \
    playbooks/site.yml --tags llm_gpu_serving --limit llm_gpu_group,localhost --diff --extra-vars "llm_active_profile=$profile"
done

specialist_limit="sim_eval_group,langflow_eval_group,dify_eval_group,localhost"
for tag in sim_docker langflow_docker dify_docker; do
  check "specialist tag $tag is accepted" 0 "$real" \
    playbooks/specialist-eval.yml --limit "$specialist_limit" --diff "specialist_eval_tag=$tag"
  expect_args "specialist tag $tag reaches Ansible as --tags beside the limit" \
    playbooks/specialist-eval.yml --limit "$specialist_limit" --diff --tags "$tag"
done
check "an unsupported specialist tag is rejected" 2 "$real" playbooks/specialist-eval.yml \
  --limit "$specialist_limit" --diff specialist_eval_tag=n8n_docker
check "a blank specialist tag is rejected" 2 "$real" playbooks/specialist-eval.yml \
  --limit "$specialist_limit" --diff specialist_eval_tag=
check "a repeated specialist tag is rejected" 2 "$real" playbooks/specialist-eval.yml \
  --limit "$specialist_limit" --diff specialist_eval_tag=sim_docker specialist_eval_tag=langflow_docker

check "benchmark survey parameters are accepted" 0 "$real" playbooks/llm-model-campaign.yml \
  config_name=mlx/cross-card machine=benchmark_target engine=mlx_lm model_size=small \
  concurrency_list=1,2 context_list=8192 power_cap_w=0 \
  benchmark_endpoint_root=https://benchmark-target.invalid benchmark_cache_path=/MODEL_CACHE
benchmark_json="$(tail -n 1 "$STUB_ARGS")"
if printf '%s' "$benchmark_json" | jq -e \
  '.benchmark_endpoint_root == "https://benchmark-target.invalid" and
   .benchmark_cache_path == "/MODEL_CACHE" and .power_cap_w == "0"' >/dev/null; then
  echo "ok   benchmark endpoint, cache and power values are passed as parameters"
else
  echo "FAIL benchmark endpoint, cache and power values are passed as parameters"
  FAIL=1
fi

check "benchmark survey requires an endpoint and cache parameter" 2 "$real" \
  playbooks/llm-model-campaign.yml config_name=mlx/cross-card machine=benchmark_target \
  engine=mlx_lm model_size=small concurrency_list=1 context_list=8192 power_cap_w=0

# Exercise every supported benchmark selector against the runtime wrapper.
for config in llama-cpp/cross-card vllm/cross-card mlx/cross-card \
  lm-eval/quick-intelligence lm-eval/gpqa-diamond evalscope/livecodebench \
  gbench/golden-smoke gbench/stress-agentic gbench/capability-unsat; do
  check "benchmark config $config is accepted" 0 "$real" playbooks/llm-model-campaign.yml \
    config_name="$config" machine=benchmark_target engine=vllm model_size=small \
    concurrency_list=1,2,4,8 context_list=65536 power_cap_w=0 \
    benchmark_endpoint_root=https://benchmark-target.invalid benchmark_cache_path=/MODEL_CACHE
done
check "an unsupported benchmark config is rejected" 2 "$real" playbooks/llm-model-campaign.yml \
  config_name=lm-eval/unlisted machine=benchmark_target engine=vllm model_size=small \
  concurrency_list=1 context_list=8192 power_cap_w=0 \
  benchmark_endpoint_root=https://benchmark-target.invalid benchmark_cache_path=/MODEL_CACHE

# Collections install into a per-run directory that leads ANSIBLE_COLLECTIONS_PATH,
# so a concurrent run's different pin in a shared directory cannot reach this run.
GALAXY_DIR="$STUB_DIR/galaxy-bin"
mkdir -p "$GALAXY_DIR" "$STUB_DIR/req"
cat >"$GALAXY_DIR/ansible-galaxy" <<'GALAXY'
#!/usr/bin/env bash
if [ "$1" = collection ]; then
  [ "${GALAXY_FAIL:-}" = 1 ] && exit 1
  [ -z "${GALAXY_HANG:-}" ] || sleep "$GALAXY_HANG"
  while [ "$#" -gt 0 ]; do
    [ "$1" = -p ] && printf '%s\n' "$2" >"$GALAXY_LOG"
    [ "$1" = -r ] && cat "$2" >>"${GALAXY_REQ:-/dev/null}"
    shift
  done
fi
exit 0
GALAXY
chmod +x "$GALAXY_DIR/ansible-galaxy"
cat >"$STUB_DIR/env-runner.sh" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$ANSIBLE_COLLECTIONS_PATH" >"$PATH_LOG"
printf 'PLAY RECAP *****\nweb-01 : ok=1 changed=0 unreachable=0 failed=0\n'
STUB
chmod +x "$STUB_DIR/env-runner.sh"
: >"$STUB_DIR/req/requirements.yml"
export GALAXY_LOG="$STUB_DIR/galaxy-dir" PATH_LOG="$STUB_DIR/path-seen"
(cd "$STUB_DIR/req" && env -u BAO_ADDR PATH="$GALAXY_DIR:$PATH" ANSIBLE_COLLECTIONS_PATH=/shared bash "$WRAPPER" "$STUB_DIR/env-runner.sh") >/dev/null 2>&1
installed="$(cat "$GALAXY_LOG" 2>/dev/null)"
seen="$(cat "$PATH_LOG" 2>/dev/null)"
if [ -n "$installed" ] && [ "$seen" = "$installed:/shared" ] && [ ! -e "$installed" ]; then
  echo "ok   collections install privately, lead the search path, and are removed after the run"
else
  echo "FAIL collections install privately, lead the search path, and are removed after the run (installed=$installed seen=$seen)"
  FAIL=1
fi
if (cd "$STUB_DIR/req" && env -u BAO_ADDR GALAXY_FAIL=1 PATH="$GALAXY_DIR:$PATH" bash "$WRAPPER" "$STUB_DIR/env-runner.sh") >/dev/null 2>&1; then
  echo "FAIL a failed collection install stops the run"
  FAIL=1
else
  echo "ok   a failed collection install stops the run"
fi
# A stalled download holds the task slot until something stops it, so the task
# rail covers the install as well as the playbook.
rm -f "$PATH_LOG"
install_start="$(date +%s)"
if (cd "$STUB_DIR/req" && env -u BAO_ADDR -u SEMAPHORE_RAIL_STARTED GALAXY_HANG=60 PATH="$GALAXY_DIR:$PATH" bash "$WRAPPER" --rail-sec=2 "$STUB_DIR/env-runner.sh") >/dev/null 2>&1; then
  echo "FAIL a hung collection install is stopped by the task rail"
  FAIL=1
elif [ $(( $(date +%s) - install_start )) -lt 20 ] && [ ! -e "$PATH_LOG" ]; then
  echo "ok   a hung collection install is stopped by the task rail and runs nothing"
else
  echo "FAIL a hung collection install is stopped by the task rail and runs nothing (took $(( $(date +%s) - install_start ))s)"
  FAIL=1
fi
# A tag moves, so the store holds the commit it names, here of an annotated tag.
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
git init -q "$STUB_DIR/col"
col_commit="$(git -C "$STUB_DIR/col" commit-tree -m first "$(git -C "$STUB_DIR/col" mktree </dev/null)")"
col_tag="$(printf 'object %s\ntype commit\ntag v1\ntagger t <t@example.invalid> 0 +0000\n\nv1\n' "$col_commit" | git -C "$STUB_DIR/col" mktag)"
git -C "$STUB_DIR/col" update-ref refs/tags/v1 "$col_tag"
# A ref whose name only ends in the asked one, sorting after it.
git -C "$STUB_DIR/col" update-ref refs/tags/vendor/refs/tags/v1 "$(git -C "$STUB_DIR/col" commit-tree -m other "$(git -C "$STUB_DIR/col" mktree </dev/null)")"
mkdir -p "$STUB_DIR/tagged"
printf 'collections:\n  - name: %s\n    type: git\n    version: v1\n' "$STUB_DIR/col" >"$STUB_DIR/tagged/requirements.yml"
(cd "$STUB_DIR/tagged" && env -u BAO_ADDR -u SEMAPHORE_RAIL_STARTED PATH="$GALAXY_DIR:$PATH" ANSIBLE_COLLECTIONS_PATH="$STUB_DIR/shared" bash "$WRAPPER" "$STUB_DIR/env-runner.sh") >/dev/null 2>&1
if grep -qr "version: $col_commit" "$STUB_DIR/shared-by-pins"; then
  echo "ok   a git tag is installed and stored as the commit it names"
else
  echo "FAIL a git tag is installed and stored as the commit it names"
  FAIL=1
fi
mkdir -p "$STUB_DIR/unknown"
printf 'collections:\n  - name: %s\n    type: git\n    version: nope\n' "$STUB_DIR/col" >"$STUB_DIR/unknown/requirements.yml"
(cd "$STUB_DIR/unknown" && env -u BAO_ADDR -u SEMAPHORE_RAIL_STARTED GALAXY_REQ="$STUB_DIR/unknown.log" PATH="$GALAXY_DIR:$PATH" ANSIBLE_COLLECTIONS_PATH="$STUB_DIR/shared" bash "$WRAPPER" "$STUB_DIR/env-runner.sh") >/dev/null 2>&1
if grep -q 'version: nope' "$STUB_DIR/unknown.log"; then
  echo "ok   a ref that cannot be read keeps its name and goes to Galaxy"
else
  echo "FAIL a ref that cannot be read keeps its name and goes to Galaxy"
  FAIL=1
fi
mkdir -p "$STUB_DIR/slow-git"
cat >"$STUB_DIR/slow-git/git" <<'GIT'
#!/usr/bin/env bash
[ "$1" = ls-remote ] && exec sleep 30
exec "$REAL_GIT" "$@"
GIT
chmod +x "$STUB_DIR/slow-git/git"
install_start="$(date +%s)"
(cd "$STUB_DIR/tagged" && env -u BAO_ADDR SEMAPHORE_RAIL_STARTED=$(( install_start - 1000 )) REAL_GIT="$(command -v git)" \
  PATH="$STUB_DIR/slow-git:$GALAXY_DIR:$PATH" bash "$WRAPPER" "$STUB_DIR/env-runner.sh") >/dev/null 2>&1
rc=$?
if [ "$rc" -eq 124 ] && [ $(( $(date +%s) - install_start )) -lt 20 ]; then
  echo "ok   a rail spent before a ref lookup stops the lookup and ends with 124"
else
  echo "FAIL a rail spent before a ref lookup stops the lookup and ends with 124 (rc=$rc, took $(( $(date +%s) - install_start ))s)"
  FAIL=1
fi

# Task rail: 900 seconds by default, --rail-sec=N raises one template's allowance,
# the clock starts at the wrapper's first entry, and the playbook gate is handed
# the seconds left. The stub records that budget next to its arguments.
echo "== task rail =="
RAIL_DIR="$STUB_DIR/rail"
mkdir -p "$RAIL_DIR"
cat >"$RAIL_DIR/run-ansible.sh" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$STUB_ARGS"
printf '%s\n' "${SEMAPHORE_MAX_TASK_DURATION_SEC:-unset}" >"$STUB_ARGS.budget"
[ -z "${STUB_SLEEP:-}" ] || sleep "$STUB_SLEEP"
printf 'PLAY RECAP *****\nweb-01 : ok=1 changed=0 unreachable=0 failed=0\n'
STUB
chmod +x "$RAIL_DIR/run-ansible.sh"

rail_run() { # [--rail-sec=N] then the wrapper's other arguments; the caller sets the clock and stub env
  local rail=()
  if [[ "${1:-}" == --rail-sec=* ]]; then rail=("$1"); shift; fi
  (cd "$RAIL_DIR" && env -u BAO_ADDR bash "$WRAPPER" "${rail[@]}" ./run-ansible.sh "$@") >/dev/null 2>"$STUB_ARGS.err"
}
budget_between() { # min max: the stub's recorded budget is an integer in range
  local b
  b="$(cat "$STUB_ARGS.budget" 2>/dev/null || true)"
  [[ "$b" =~ ^[0-9]+$ ]] && [ "$b" -ge "$1" ] && [ "$b" -le "$2" ]
}
rail_report() { # name passed(0/1)
  if [ "$2" -eq 0 ]; then echo "ok   $1"; else echo "FAIL $1"; FAIL=1; fi
}

unset SEMAPHORE_RAIL_STARTED STUB_SLEEP
rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run playbooks/site.yml --limit web_group,localhost; rc=$?
ok=1
if [ "$rc" -eq 0 ] && budget_between 890 900 && ! grep -q -- '--rail-sec' "$STUB_ARGS"; then ok=0; fi
rail_report "a run with no --rail-sec gets the 900-second rail" "$ok"

rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run --rail-sec=3600 playbooks/site.yml --limit web_group,localhost; rc=$?
ok=1
if [ "$rc" -eq 0 ] && budget_between 3590 3600 && ! grep -q -- '--rail-sec' "$STUB_ARGS"; then ok=0; fi
rail_report "--rail-sec=3600 raises the allowance and is not passed to Ansible" "$ok"

for bad in --rail-sec=soon --rail-sec=0 --rail-sec=-5; do
  rail_run "$bad" playbooks/site.yml --limit web_group,localhost; rc=$?
  ok=1
  if [ "$rc" -eq 2 ]; then ok=0; fi
  rail_report "$bad is refused" "$ok"
done
rail_run --rail-sec=900 --rail-sec=3600 playbooks/site.yml --limit web_group,localhost; rc=$?
ok=1
if [ "$rc" -eq 2 ]; then ok=0; fi
rail_report "a repeated --rail-sec is refused" "$ok"

# Task overrides and name=value pairs are appended after the template's own
# arguments, so a --rail-sec found anywhere but first is a task's attempt to raise
# the rail. It must be refused before the run starts, whatever its position.
rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run playbooks/site.yml --limit web_group,localhost --rail-sec=3600; rc=$?
ok=1
if [ "$rc" -eq 2 ] && [ ! -e "$STUB_ARGS" ]; then ok=0; fi
rail_report "an appended --rail-sec=3600 after the playbook does not raise the rail and runs nothing" "$ok"

rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run --rail-sec=900 playbooks/site.yml --limit web_group,localhost --rail-sec=3600; rc=$?
ok=1
if [ "$rc" -eq 2 ] && [ ! -e "$STUB_ARGS" ]; then ok=0; fi
rail_report "an appended --rail-sec=3600 after a template's own 900 is refused and runs nothing" "$ok"

rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run playbooks/site.yml --rail-sec=3600 --limit web_group,localhost; rc=$?
ok=1
if [ "$rc" -eq 2 ] && [ ! -e "$STUB_ARGS" ]; then ok=0; fi
rail_report "an interior --rail-sec=3600 is refused and runs nothing" "$ok"

rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run playbooks/site.yml --limit web_group,localhost --rail-sec; rc=$?
ok=1
if [ "$rc" -eq 2 ] && [ ! -e "$STUB_ARGS" ]; then ok=0; fi
rail_report "a bare --rail-sec is refused and runs nothing" "$ok"

rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
(cd "$RAIL_DIR" && env -u BAO_ADDR bash "$WRAPPER" --rail-sec=3600) >/dev/null 2>&1; rc=$?
ok=1
if [ "$rc" -eq 2 ] && [ ! -e "$STUB_ARGS" ]; then ok=0; fi
rail_report "a first --rail-sec with no script or playbook is refused" "$ok"

export SEMAPHORE_RAIL_STARTED=$(( $(date +%s) - 890 ))
rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run playbooks/site.yml --limit web_group,localhost; rc=$?
ok=1
if [ "$rc" -eq 0 ] && budget_between 1 11; then ok=0; fi
rail_report "the clock is inherited, so the budget left is what remains of the rail" "$ok"

export SEMAPHORE_RAIL_STARTED=$(( $(date +%s) - 1000 ))
rm -f "$STUB_ARGS" "$STUB_ARGS.budget"
rail_run playbooks/site.yml --limit web_group,localhost; rc=$?
ok=1
if [ "$rc" -eq 124 ] && [ ! -e "$STUB_ARGS" ]; then ok=0; fi
rail_report "a rail spent before the playbook starts runs nothing and ends with 124" "$ok"
unset SEMAPHORE_RAIL_STARTED

# The stub's sleep is a grandchild that would hold the output pipe for 3 seconds;
# finishing inside 2 seconds shows the rail took the whole session, not the stub only.
export STUB_SLEEP=3
rail_start=$SECONDS
rail_run --rail-sec=1 playbooks/site.yml --limit web_group,localhost; rc=$?
rail_elapsed=$((SECONDS - rail_start))
unset STUB_SLEEP
ok=1
if [ "$rc" -eq 124 ] && [ "$rail_elapsed" -le 2 ]; then ok=0; fi
rail_report "a run that outlives its rail ends with 124 at the rail, grandchildren included" "$ok"
ok=1
if grep -q 'STOPPED at the 1s time limit. Do not raise the limit' "$STUB_ARGS.err"; then ok=0; fi
rail_report "a run stopped at its rail says so and says not to raise it" "$ok"

exit "$FAIL"
