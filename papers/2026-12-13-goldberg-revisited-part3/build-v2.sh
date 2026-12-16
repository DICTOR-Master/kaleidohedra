#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST): figcheck then print.mjs
set -e
cd "$(dirname "$0")"
# guard (13 Dec 2026): no date after today in the draft (a "14 December" slipped in on the 13th)
TODAY=$(TZ=Asia/Tokyo date +%s)
for d in $(grep -oE "[0-9]{1,2} December 2026" paper-v2.html | sort -u | tr " " "_"); do
  t=$(TZ=Asia/Tokyo date -d "$(echo $d | tr _ " ")" +%s); [ "$t" -le "$TODAY" ] || { echo "FUTURE DATE in paper.html: $d"; exit 1; }
done
D=2026-12-13-goldberg-revisited-part3-v2
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-kaleidohedra-papers}
OUT=DRAFT-goldberg-revisited-part3-v2.pdf
rsync -a --delete --exclude "*.pdf" --exclude CHECKLIST.md --exclude paper.html ./ $H:$R/$D/ && ssh $H "cd $R/$D && mv paper-v2.html paper.html"
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT \"Goldberg's Space-Fillers Revisited, Part III\" draft"
rsync -a $H:$R/$D/$OUT ./
