#!/bin/bash
# con-ron alone (--jobs=1) on every kernel-decided theorem of the #126 entry's compared closure (modules outside M3), one at a
# time in its own 12 GB cage: max RSS and time per declaration. Rule from the length-20 work: comparator peak ~ 16 x largest
# declaration + 4-5 GB at 16 workers. Args: built clone (default ~/lean/hepta126-palomar), output folder, name regex, CPU.
# Measures only.
export PATH=$HOME/.elan/bin:$PATH; set -u
C=${1:-$HOME/lean/hepta126-palomar}; L=${2:-$HOME/lean/hepta126-decl}; PAT=${3:-.}; CPU=${4:-20}; mkdir -p $L; cd $C || { echo "FINAL FAIL (no clone)"; exit 1; }
CR=$(lean --print-prefix)/bin/con-ron
python3 - > $L/names.txt <<'PY'
import re, pathlib
skip = {"Builds2", "GPNet", "ClassData", "ClassIsoData", "ClassBuilds"}
for f in sorted(pathlib.Path(__import__("os").environ.get("LIBDIR", "DictoHeptahedra")).glob("*.lean")):
    if f.stem in skip: continue
    ns = []; lines = f.read_text().splitlines()
    for i, l in enumerate(lines):
        m = re.match(r"namespace (\S+)", l)
        if m: ns.append(m.group(1))
        m = re.match(r"end (\S+)", l)
        if m and ns and ns[-1] == m.group(1): ns.pop()
        m = re.match(r"(?:private )?theorem (\S+)", l)
        if m:
            body = " ".join(lines[i:i+4])
            if "decide" in body:
                print(".".join(ns + [m.group(1)]))
PY
grep -E "$PAT" $L/names.txt > $L/names.sel; mv $L/names.sel $L/names.txt
tot=$(wc -l < $L/names.txt); echo "declarations: $tot"; n=0
while read -r nm; do
  n=$((n+1))
  lake env leanexport Solution -- $nm > $L/$nm.ndjson 2> $L/$nm.err || { echo "DECL $nm | export failed: $(tail -1 $L/$nm.err)"; continue; }
  systemd-run --user --wait --pipe -q -p MemoryMax=12G -p MemorySwapMax=0 --working-directory=$L taskset -c $CPU timeout 1800 /usr/bin/time -v $CR --jobs=1 --verified $L/$nm.ndjson > $L/$nm.cr 2>&1
  echo "DECL $nm | $(grep -aE '^con-ron: (accepted|rejected|error)' $L/$nm.cr | tail -1 | cut -c1-60) | maxRSS $(grep -a 'Maximum resident' $L/$nm.cr | awk '{print $NF}') KB | $(grep -a 'Elapsed' $L/$nm.cr | awk '{print $NF}')"
  rm -f $L/$nm.ndjson
  echo "PROGRESS $n/$tot $nm"
done < $L/names.txt
[ "$tot" -gt 0 ] && echo "FINAL ok" || echo "FINAL FAIL (no declarations)"
