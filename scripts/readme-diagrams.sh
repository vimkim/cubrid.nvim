#!/bin/sh
# Regenerate the README "How it works" diagrams from assets/readme/source/how-it-works.json.
# Usage: scripts/readme-diagrams.sh
# Env:   ARCHIFY  path to the Archify skill directory (default: ~/.claude/skills/archify)
set -eu
archify=${ARCHIFY:-$HOME/.claude/skills/archify}
[ -f "$archify/bin/archify.mjs" ] || { printf 'Archify not found at %s (set ARCHIFY)\n' "$archify" >&2; exit 1; }
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
node "$archify/bin/archify.mjs" finalize architecture assets/readme/source/how-it-works.json \
  "$work/how-it-works.html" --repo-root . --quality showcase --out-dir "$work/receipts" > /dev/null
for theme in light dark; do
  node "$archify/bin/export-svg.mjs" "$work/how-it-works.html" "$work/how-it-works-$theme.svg" "$theme"
  mv -f "$work/how-it-works-$theme.svg" "assets/readme/how-it-works-$theme.svg"
  printf 'wrote assets/readme/how-it-works-%s.svg\n' "$theme"
done
