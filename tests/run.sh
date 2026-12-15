#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
testroot=${CUBRID_TEST_DIR:?Set CUBRID_TEST_DIR to a fresh disposable directory}
mkdir -p "$testroot"
testroot=$(CDPATH= cd -- "$testroot" && pwd)
export CUBRID_PLUGIN_ROOT="$root"
# Native cases use CUBRID_TEST_WORKER and CUBRID_TEST_RUNTIME when set. Otherwise they use
# the worker the plugin discovers for CUBRID_TEST_SERVER and the runtime in its manifest.
paths=$(nvim --headless -u NONE -i NONE --cmd 'lua vim.opt.runtimepath:prepend(vim.env.CUBRID_PLUGIN_ROOT)' -l "$root/tests/native-paths.lua")
CUBRID_TEST_WORKER=$(printf '%s\n' "$paths" | sed -n 1p)
CUBRID_TEST_RUNTIME=$(printf '%s\n' "$paths" | sed -n 2p)
export CUBRID_TEST_WORKER CUBRID_TEST_RUNTIME
printf 'worker=%s\nruntime=%s\n' "$CUBRID_TEST_WORKER" "$CUBRID_TEST_RUNTIME" | tee "$testroot/native-identity.txt"
CUBRID_TEST_DIR="$testroot/portable" "$root/tests/run-portable.sh"
for case in native-settings show-hints integration startup dependencies-native discovery-doctor doctor-display; do
  case_dir="$testroot/native-$case"
  mkdir "$case_dir"
  mkdir "$case_dir/config" "$case_dir/data" "$case_dir/cache" "$case_dir/state"
  export CUBRID_TEST_DIR="$case_dir"
  export XDG_CONFIG_HOME="$case_dir/config" XDG_DATA_HOME="$case_dir/data" XDG_CACHE_HOME="$case_dir/cache" XDG_STATE_HOME="$case_dir/state"
  printf 'running native %s\n' "$case"
  if timeout --kill-after=5s 120s nvim --headless -u NONE --cmd 'lua vim.opt.runtimepath:prepend(vim.env.CUBRID_PLUGIN_ROOT)' -l "$root/tests/$case.lua" > "$case_dir/stdout.log" 2> "$case_dir/stderr.log"; then
    printf 'passed\n' > "$case_dir/result.txt"
  else
    status=$?
    printf 'failed %s\n' "$status" > "$case_dir/result.txt"
    cat "$case_dir/stderr.log" >&2
    exit "$status"
  fi
done
