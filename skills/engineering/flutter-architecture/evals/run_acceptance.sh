#!/usr/bin/env bash
# Copy the grader-owned acceptance tests into a case project, run them, and
# print one PASS/FAIL line per test (A1, A2, ...). Exit 1 if any test fails.
#
# Usage: evals/run_acceptance.sh <case-dir> [case-id]
# The case id defaults to the directory name without its `case-` prefix
# (case-news-filter -> news-filter); its tests live in acceptance/<case-id>/.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
case_dir="$(cd "${1:?usage: run_acceptance.sh <case-dir> [case-id]}" && pwd)"
case_id="${2:-$(basename "$case_dir")}"
case_id="${case_id#case-}"
src="$here/acceptance/$case_id"
if [ ! -d "$src" ]; then
  echo "FAIL  acceptance: no tests for case '$case_id' in $src"
  exit 1
fi
dest="$case_dir/test/_acceptance"

rm -rf "$dest"
mkdir -p "$dest"
cp "$src"/*.dart "$dest"/

cd "$case_dir"
log="$(mktemp)"
flutter test test/_acceptance --reporter json >"$log" 2>/dev/null
code=$?

python3 - "$log" <<'PY'
import json, re, sys
names, results = {}, {}
for line in open(sys.argv[1], encoding="utf-8", errors="replace"):
    line = line.strip()
    if not line.startswith("{"):
        continue
    try:
        e = json.loads(line)
    except json.JSONDecodeError:
        continue
    if e.get("type") == "testStart":
        names[e["test"]["id"]] = e["test"]["name"]
    elif e.get("type") == "testDone" and not e.get("hidden"):
        results[e["testID"]] = e["result"]
    elif e.get("type") == "error":
        results.setdefault(e["testID"], "error")
        names.setdefault(e["testID"], f"test {e['testID']}")
        print(f"      [{names.get(e['testID'])}] {e.get('error','')[:300]}")
rows = []
for tid, res in results.items():
    name = names.get(tid, str(tid))
    m = re.search(r"\b(A\d+)\b", name)
    if m:
        rows.append((int(m.group(1)[1:]), m.group(1), "PASS" if res == "success" else "FAIL", name))
if not rows:
    print("FAIL  acceptance: no A* test results (compile error?)")
for _, aid, status, name in sorted(rows):
    print(f"{status}  {aid}  {name}")
PY

if [ $code -ne 0 ]; then
  # surface compile errors, which the json reporter only shows as one line
  flutter test test/_acceptance 2>&1 | grep -E "Error:|error:" | head -20
fi
exit $code
