#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST): figcheck then print.mjs
set -e
cd "$(dirname "$0")"
D=2026-12-07-heptahedra-lattices
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-kaleidohedra-papers}
OUT=DRAFT-heptahedra-lattices.pdf
rsync -a --delete --exclude '*.pdf' --exclude 'CHECKLIST.md' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT \"DICTO Heptahedra Build Every Crystal Lattice\" draft"
rsync -a $H:$R/$D/$OUT ./
