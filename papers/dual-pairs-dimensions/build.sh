#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST): figcheck then print.mjs
set -e
cd "$(dirname "$0")"
D=dual-pairs-dimensions
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-kaleidohedra-papers}
rsync -a --delete --exclude '*.pdf' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D DRAFT-91-every-cell-golden-cut-v4.pdf 'Four-Dimensional Solids Whose Every Cell Is a Golden Cut' draft"
rsync -a $H:$R/$D/DRAFT-91-every-cell-golden-cut-v4.pdf ./
