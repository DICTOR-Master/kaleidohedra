#!/bin/bash
# Drawing sweep, batch B5 (Part V, Goldberg 1982 enneahedra, pp. 300-305 = PDF pages 4-9 at 200 dpi): each of the 41 drawings
# fitted with our exact piece AND a wrong model, single view, corner pose solver (dsweep_fit.py). Crop boxes: p5_drawcrops.py.
# Wrong model = the piece of the next drawing on the same page (last -> first): a fixed rule, chosen before any fit.
# Parent edges (flag p) where p5_drawfit's WITHPARENT hook has a parent (9-XIX, 9-XX, 9-XXII, 9-XXII-1, 9-XXVIII, 9-XXIX, 9-XXX);
# the wrong model gets the same flag only if it has a parent, else the row is fitted without parents for both.
# Pilot (29 Dec): drawings that show a dashed parent the model file does not hold (9-IV) do not fit; such rows are read as
# UNDECIDED (parent missing), never as not matched. Run from ~/scratch/dsweep on the compute host. With Claude (Anthropic).
set -o pipefail
cd ~/scratch/dsweep || exit 1
S=studies/2026-12-28-goldberg-division-atlas/scripts
PY="${PY:?set PY to the compute host python}"
mkdir -p pages; ok=1; : > b5.log
for p in 4 5 6 7 8 9; do
  [ -f pages/g9m-0$p.png ] || pdftoppm -r 200 -f $p -l $p -gray -png ~/library/papers/Goldberg-1982-On-the-space-filling-enneahedra.pdf pages/g9m
  R=$($PY -I -c "
import json; exec(open('studies/2026-12-23-goldberg-part5-enneahedra/scripts/p5_drawcrops.py').read())
M = json.load(open('models.json')); c = list(C[$p].items()); out = []
for i, (s, b) in enumerate(c):
    w = c[(i + 1) % len(c)][0]; f = 'p' if M[s].get('Q') and M[w].get('Q') else ''
    out.append(':'.join([s] + [str(v) for v in b] + [s, w, f]))
print(','.join(out))")
  echo "PROGRESS page $p"
  $PY -I -u $S/dsweep_fit.py models.json pages/g9m-0$p.png "$R" out_b5 2>&1 | tee -a b5.log | grep -q "FINAL ok" || ok=0
done
grep -E "^ROW" b5.log
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
