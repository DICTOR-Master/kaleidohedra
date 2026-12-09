#!/bin/sh
# paper.html -> DRAFT PDF on the print host. Refuses to print if figcheck reports any broken image
# (9 Dec 2026: Version 4 was released with 8 figures pointing to missing files).
set -e
cd "$(dirname "$0")"
D=book-golden-cycle
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-kaleidohedra-papers}
OUT=${1:-DRAFT-golden-cycle.pdf}
rsync -a --exclude '*.pdf' --exclude '*.zip' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D > /tmp/figcheck-$D.txt 2>&1; if grep -qi 'broken' /tmp/figcheck-$D.txt; then grep -i broken /tmp/figcheck-$D.txt; echo 'REFUSED: broken images'; exit 1; fi; LIGHT_DPI=\${LIGHT_DPI:-200} node print.mjs $D $OUT 'The Golden Cycle' draft"
rsync -a $H:$R/$D/$OUT ./
