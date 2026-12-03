#!/bin/bash
# Palomar layout for #127 (Proposition 1, Theorem 2, Proposition 3, Proposition 4; one-sided and two-sided words): scaffold, build, comparator, comparator negative control.
# Runs on the compute host from the study mirror; the entry folder is prepared, NOT submitted and NOT pushed anywhere.
set -u
export PATH=$HOME/.elan/bin:$PATH
# Usage: bash entry_check.sh <entry folder> <folder of the #126 entry, the template>
E=$(cd "$1" && pwd); T=$(cd "$2" && pwd); ok=1
cd "$E" || exit 1
# scaffold from the #126 entry (template files only; the library, Challenge, Solution, README and yaml are this entry's own)
for f in Gemfile Gemfile.lock LICENSE lean-toolchain .gitignore; do [ -e "$f" ] || cp -a "$T/$f" .; done
[ -d scripts ] || cp -a "$T/scripts" .; [ -d test ] || cp -a "$T/test" .
mkdir -p docbuild .lake/packages
cp "$T/docbuild/lean-toolchain" docbuild/
sed 's/"DictoHeptahedra"/"DictoStacking"/' "$T/docbuild/lakefile.toml" > docbuild/lakefile.toml
sed 's/"DictoHeptahedra"/"DictoStacking"/' "$T/docbuild/lake-manifest.json" > docbuild/lake-manifest.json
sed 's/"name": "DictoHeptahedra"/"name": "DictoStacking"/' "$T/lake-manifest.json" > lake-manifest.json
for p in "$T"/.lake/packages/*; do b=$(basename "$p"); [ -L ".lake/packages/$b" ] && rm ".lake/packages/$b"; [ -e ".lake/packages/$b" ] || cp -al "$(readlink -f "$p")" ".lake/packages/$b"; done  # hard-linked copies, as the earlier checks: the comparator sandbox does not follow links out of the folder
echo "PROGRESS 1/5 scaffold"
taskset -c 16-19 lake build > entry_build.out 2>&1; grep -B2 -A14 ": error" entry_build.out | head -120; tail -2 entry_build.out
grep -q "Build completed successfully" entry_build.out || ok=0
echo "PROGRESS 2/5 build"
python3 scripts/check-lean-sources.py 2>&1 | tail -5
printf 'import Solution\n' > /tmp/ax127.lean
for n in $(python3 -c "import json;print(' '.join(json.load(open('comparator.json'))['theorem_names']))"); do printf '#print axioms %s\n' "$n" >> /tmp/ax127.lean; done
taskset -c 16-19 lake env lean /tmp/ax127.lean 2>&1 | tee entry_axioms.out
NT=$(python3 -c "import json;print(len(json.load(open('comparator.json'))['theorem_names']))")
[ "$(grep -c '\[propext, Classical.choice, Quot.sound\]' entry_axioms.out)" -eq "$NT" ] || ok=0
grep -q sorryAx entry_axioms.out && ok=0
echo "PROGRESS 3/5 axioms"
taskset -c 16-19 bash scripts/verify-comparator.sh > entry_comparator.out 2>&1; c=$?
tail -15 entry_comparator.out; echo "comparator exit $c"; [ $c -eq 0 ] || ok=0
echo "PROGRESS 4/5 comparator"
# negative controls: a changed Challenge statement must be rejected by the comparator (five bonds; a wrong value in the six
# sets of Proposition 4 (b); at a c plane the pentagon inside the triangle, Proposition 3)
negcmp() {  # $1 sed expression, $2 text that must then be in Challenge.lean
  N=$(mktemp -d "$(dirname "$E")/.hepta127-negcmp.XXXX")   # temporary, beside the entry (hard links need one file system); removed below
  (cd "$E" && tar --exclude=./.lake/packages -cf - .) | (cd "$N" && tar -xf -)
  mkdir -p "$N/.lake/packages"; for p in "$E"/.lake/packages/*; do cp -al "$p" "$N/.lake/packages/"; done; cd "$N"
  sed -i "$1" Challenge.lean
  grep -q "$2" Challenge.lean || ok=0
  taskset -c 16-19 lake build Challenge > /dev/null 2>&1 # allow-devnull (the changed Challenge only has to compile; sorry is allowed there)
  taskset -c 16-19 bash scripts/verify-comparator.sh > negcmp.out 2>&1; nc=$?
  tail -6 negcmp.out; echo "negative comparator ($2) exit $nc (must be nonzero)"; [ $nc -ne 0 ] || ok=0
  cd "$E"; rm -rf "$N"
}
negcmp '0,/∃ L : List P, L.length = 4 ∧/s//∃ L : List P, L.length = 5 ∧/' "L.length = 5"
negcmp '0,/(39, 16, 314), (43, 18, 286)]/s//(39, 16, 314), (43, 18, 288)]/' "(43, 18, 288)"
negcmp "s/faceIn w M t true m ⊆ faceIn w M t' κ' m) ∧/faceIn w M t' κ' m ⊆ faceIn w M t true m) ∧/" "faceIn w M t' κ' m ⊆ faceIn w M t true m"
# two-sided words: h and c swapped across a plane; slab 0 instead of slab 1 claimed fixed
negcmp 's|(w m = true → sq (a - b) = 25 / 3|(w m = false → sq (a - b) = 25 / 3|' "(w m = false → sq (a - b) = 25 / 3"
negcmp 's|    G2 w M 1 = Equiv.refl P ∧|    G2 w M 0 = Equiv.refl P ∧|' "G2 w M 0 = Equiv.refl P"
echo "PROGRESS 5/5 negative comparator"
[ $ok -eq 1 ] && echo "ENTRY ok" || echo "ENTRY FAIL"
