#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST, the host with pypdf for the Author field): figcheck then print.mjs
# Figures (run in scripts/, python with matplotlib, scipy, Pillow; S = ../../../studies/2026-12-21-heptahedra-any-apex/scripts):
#   fig_corner.py $S ../figures ../../dicto-logo.png  (Figures 1, 2, 3; geometry from $S/whole_shells.py). Kit: figkit.py.
#   exact_screens.py exact_screens.json  (Section 5: shared shapes, node table, one length; exact in Q(sqrt5); log FINAL ok)
set -e
cd "$(dirname "$0")"
D=2026-12-30-heptahedra-corner-variants
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-k-research/papers}
OUT=DRAFT-heptahedra-corner-variants.pdf
# guard: banned wording (names are DICTO's; no labels of his questions or proposals)
if grep -n -i -E "DICTO asked|DICTO's question|DICTO proposed|in plain words" paper.html; then echo "GUARD: banned wording"; exit 1; fi
rsync -a --delete --exclude '*.pdf' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT 'DICTO Heptahedra Grown from a Corner' draft"
rsync -a $H:$R/$D/$OUT ./
