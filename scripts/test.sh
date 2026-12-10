#!/bin/sh
# Run the headless Neovim suite with local defaults.
# Usage: scripts/test.sh [portable|all]
#   portable  tests/run-portable.sh (the suite CI runs)
#   all       tests/run.sh (portable suite plus native parser cases)
# CUBRID_TEST_DIR defaults to a fresh directory under /tmp. The schema tests open a
# Unix socket inside it, and socket paths are limited to about 100 bytes.
# CUBRID_TEST_SERVER defaults to cubrid-language-server on PATH.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
mode=${1:-portable}
case "$mode" in
  portable) runner="$root/tests/run-portable.sh" ;;
  all) runner="$root/tests/run.sh" ;;
  *) printf 'Usage: %s [portable|all]\n' "$0" >&2; exit 2 ;;
esac
if [ -z "${CUBRID_TEST_SERVER:-}" ]; then
  CUBRID_TEST_SERVER=$(command -v cubrid-language-server) || {
    printf 'cubrid-language-server is not on PATH; set CUBRID_TEST_SERVER to its absolute path\n' >&2
    exit 1
  }
fi
CUBRID_TEST_DIR=${CUBRID_TEST_DIR:-$(mktemp -d /tmp/cubrid-nvim-test.XXXXXX)}
export CUBRID_TEST_DIR CUBRID_TEST_SERVER
printf 'test dir: %s\nserver: %s\n' "$CUBRID_TEST_DIR" "$CUBRID_TEST_SERVER"
"$runner"
