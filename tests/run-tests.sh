#!/usr/bin/env bash
# Runs the regression suite against simulated Teams/Graph cmdlets. Nothing touches a real tenant.
# Needs: python3, node with playwright (npm i playwright; npx playwright install chromium), pwsh 7+.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PWSH="${PWSH:-pwsh}"
WORK="$ROOT/tests/work"
cd "$ROOT"
python3 build.py
"$PWSH" -NoProfile -File tests/powershell/parseall.ps1
rm -rf "$WORK"; mkdir -p "$WORK"/{run,runp,runm,runs,runl}
cp tests/powershell/*.ps1 tests/ui/*.js "$WORK"/
cp wizard.html "$WORK/full.html"; cp src/templates/discover.ps1.txt "$WORK/"
cd "$WORK"
step() { echo; echo "######## $*"; }
clean() { for d in "$@"; do rm -rf "$d/snapshots" "$d/logs" "$d/kit-info.json"; done; }

step "Build + idempotency + rollback";  node t33.js; cp out_build.txt run/Build-TeamsPhone.ps1; cp out_rollback.txt run/Rollback-TeamsPhone.ps1; "$PWSH" -NoProfile -File test.ps1 | grep -E '=====|exit=|changes|remaining'
step "Pilot numbers + swap";             node t16.js >/dev/null; "$PWSH" -NoProfile -File testpilot.ps1 | grep -E '^=====|exit='
step "Update (Manage)";                  node t22.js >/dev/null; "$PWSH" -NoProfile -File testupd.ps1 | grep -E '^==|exit=|after undo'
step "Menu keys";                        clean runm; node t24.js >/dev/null; "$PWSH" -NoProfile -File testmenu.ps1 | grep -E '^==|exit='
step "Names shown on calls";             clean run runm; node t23.js >/dev/null; "$PWSH" -NoProfile -File testnames.ps1 | grep -E 'exit='; "$PWSH" -NoProfile -File testupdnames.ps1 | grep -E 'exit='
step "Kit stamp + live read";            node t26.js >/dev/null; "$PWSH" -NoProfile -File testlive.ps1 | grep -E 'STAMP|exit=|kind='
step "Discovery readiness";              "$PWSH" -NoProfile -File testready.ps1 | grep -v '^\s*\['
step "Supervisors, call history, call-back, 911 alerts"
node t34.js >/dev/null
python3 - <<'PY'
p = open('runs/Update-TeamsPhone.ps1').read()
p = p.replace('"callbackAs": false', '"callbackAs": true', 1).replace('"raPaygSku": ""', '"raPaygSku": "Microsoft_Teams_Calling_Plan_pay_as_you_go_(country_zone_1)"', 1)
open('runs/Update-TeamsPhone.ps1', 'w').write(p)
PY
"$PWSH" -NoProfile -File testsup.ps1 | grep -E '^==|exit=|after undo|0 change'
"$PWSH" -NoProfile -File testsup2.ps1
step "UI at phone width + live compare + browser download"; node t25.js | grep -E 'DIFF ROWS|scrollWidth|ERR'; node t36.js
echo; echo "Done. Read the output above: every exit= should be 0 except the steps that are meant to stop (missing licence, missing audio, older kit, old module)."
