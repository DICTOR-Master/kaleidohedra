#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST, the host with pypdf for the Author field): figcheck then print.mjs
# Figures: scripts/fig_ladder.py and scripts/fig_dodeca_icosa.py, rendered on the compute host (python with matplotlib, scipy).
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
