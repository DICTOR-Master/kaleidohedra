#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST): figcheck then print.mjs
set -e
cd "$(dirname "$0")"
D=2026-12-09-goldberg-revisited-part2
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-kaleidohedra-papers}
OUT=DRAFT-goldberg-revisited-part2.pdf
rsync -a --delete --exclude '*.pdf' --exclude 'CHECKLIST.md' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT \"Goldberg's Space-Fillers Revisited, Part II\" draft"
rsync -a $H:$R/$D/$OUT ./
