#!/bin/bash
# Drawing sweep, batch B6 (Part VI, Goldberg 1982 Structural Topology 7, pp. 42-44 at 200 dpi): every cropped decahedron drawing
# fitted with our exact piece AND a wrong model (a sibling, same parent where there is one: the hardest control), single view,
# corner pose solver (dsweep_fit.py). Crop boxes: p6_drawcrops.py (27 Dec). Flags as p6_drawfit's runs: p = parent dashed in the
# drawing, v = opaque drawing. 10-XIII also without the parent (row 10-XIII-np), since the pilot showed both readings.
# Run from ~/scratch/dsweep on the compute host (models.json from dsweep_models.py; pages in ~/scratch/p6draw). With Claude (Anthropic).
set -o pipefail
cd ~/scratch/dsweep || exit 1
S=studies/2026-12-28-goldberg-division-atlas/scripts
PY="${PY:?set PY to the compute host python}"
box() { $PY -I -c "exec(open('studies/2026-12-23-goldberg-part6-decahedra/scripts/p6_drawcrops.py').read())
for p in C:
    if '$1' in C[p]: print(p, ':'.join(map(str, C[p]['$1'])))"; }
row() {  # DRAWLABEL SYM WRONG FLAGS
  set -- $1 $2 $3 $4; read p b < <(box $2); echo "$p $1:$b:$2:$3:$4"; }
ROWS="10-II 10-II 10-XXV -
10-XII 10-XII 10-XIV v
10-XIII 10-XIII 10-XVIII p
10-XIII-np 10-XIII 10-XVIII -
10-XIV 10-XIV 10-XVII p
10-XV 10-XV 10-XVII p
10-XVI 10-XVI 10-XV v
10-XVII 10-XVII 10-XIV p
10-XVIII 10-XVIII 10-XXVI -
10-XIX 10-XIX 10-XVIII p
10-XX 10-XX 10-XXVI v
10-XXI 10-XXI 10-XX p
10-XXII 10-XXII 10-XXVI p
10-XXIII 10-XXIII 10-XII p
10-XXV 10-XXV 10-II p
10-XXVI 10-XXVI 10-XXII -"
ok=1; : > b6.log
for p in 4 5 6; do
  R=$(echo "$ROWS" | while read l s w f; do [ "$f" = - ] && f=; row $l $s $w "$f"; done | awk -v p=$p '$1==p {print $2}' | paste -sd,)
  [ -z "$R" ] && continue
  echo "PROGRESS page $p"
  $PY -I -u $S/dsweep_fit.py models.json ~/scratch/p6draw/g10m-$p-$p.png "$R" out_b6 2>&1 | tee -a b6.log | grep -q "FINAL ok" || ok=0
done
grep -E "^ROW" b6.log
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
