#!/usr/bin/env bash
set -euo pipefail

# Every constant that Challenge.lean declares (definitions, abbreviations, theorems and the auxiliary constants
# Lean makes for them) must exist in the environment of Solution.lean with the same name, the same universe
# parameters and the same type, and, for every constant that is not a theorem, the same value. Theorems are
# compared by their statements only (the Challenge proofs are `sorry`). Run after `lake build`.
repository_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repository_root"

work=$(mktemp -d "${TMPDIR:-/tmp}/check-constants.XXXXXX")
trap 'rm -rf "$work"' EXIT

for module in Challenge Solution; do
  cat > "$work/$module.lean" <<EOF
import $module
open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let some idx := env.getModuleIdx? \`$module | throwError "module $module not found"
  let mut out : Array String := #[]
  for (n, ci) in env.constants.toList do
    if env.getModuleIdxFor? n == some idx then
      let v := match ci with
        | .thmInfo _ => "theorem"
        | _ => match ci.value? with
          | some e => toString e.hash
          | none => "no-value"
      out := out.push s!"{n}\t{ci.levelParams}\t{ci.type.hash}\t{v}"
  for line in out.qsort (· < ·) do
    IO.println line
EOF
  lake env lean "$work/$module.lean" | LC_ALL=C sort > "$work/$module.txt"
done

count=$(wc -l < "$work/Challenge.txt")
if [ "$count" -eq 0 ]; then
  echo "FAIL: no constants read from Challenge" >&2
  exit 1
fi
missing=$(LC_ALL=C comm -23 "$work/Challenge.txt" "$work/Solution.txt")
if [ -n "$missing" ]; then
  echo "FAIL: these Challenge constants differ in Solution or are missing there:"
  printf '%s\n' "$missing"
  exit 1
fi
echo "constants OK: all $count constants of Challenge are identical in Solution"
cut -f1 "$work/Challenge.txt"
