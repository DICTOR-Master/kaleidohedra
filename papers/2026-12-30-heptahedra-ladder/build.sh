#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST, the host with pypdf for the Author field): figcheck then print.mjs
# Figures (run in scripts/, python with matplotlib, scipy, Pillow; S = ../../../studies/2026-12-30-dodeca-icosa-heptahedra/scripts):
#   fig_ladder.py ../figures ../../dicto-logo.png  (Figures 1, 2);  fig_dodeca_icosa.py $S ../figures ../../dicto-logo.png  (Figures 3, 4);
#   fig_flat_five.py $S/flat_five_geom.json ../figures ../../dicto-logo.png  (Figure 5; the json is written by $S/flat_five.py). Kit: figkit.py.
set -e
cd "$(dirname "$0")"
D=2026-12-30-heptahedra-ladder
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-k-research/papers}
OUT=DRAFT-heptahedra-ladder.pdf
# guard: the piece is named by DICTO; no leftover placeholder wording
if grep -n -i -E "flat C60 piece|DICTO asked|DICTO's question|DICTO proposed|in plain words" paper.html; then echo "GUARD: placeholder or banned wording"; exit 1; fi
rsync -a --delete --exclude '*.pdf' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT 'From Cube to C60' draft"
rsync -a $H:$R/$D/$OUT ./
