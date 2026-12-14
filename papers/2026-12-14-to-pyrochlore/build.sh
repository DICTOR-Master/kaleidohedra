#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST): figcheck then print.mjs
set -e
cd "$(dirname "$0")"
# guard (13 Dec 2026): no date after today in the draft (guard kept from Part III)
TODAY=$(TZ=Asia/Tokyo date +%s)
for d in $(grep -oE "[0-9]{1,2} December 2026" paper.html | sort -u | tr " " "_"); do
  t=$(TZ=Asia/Tokyo date -d "$(echo $d | tr _ " ")" +%s); [ "$t" -le "$TODAY" ] || { echo "FUTURE DATE in paper.html: $d"; exit 1; }
done
# guard (DICTO 14 Dec 2026, rule feedback-dicto-proposed): his ideas are proposals, never questions
if grep -n -i -E "DICTO asked|DICTO wondered|DICTO's question|its questions|the questions? (on|whether)|questions? to (DICTO|us)" paper.html; then echo "QUESTION FRAMING of DICTO's ideas: write 'DICTO proposed'"; exit 1; fi
# guard (DICTO 14 Dec 2026, rule feedback-exact-not-float): every check script the paper cites, except figure scripts, must be on the
# list of exact scripts (EXACT.list: integer / rational arithmetic, or floats only to screen before an exact decision)
for f in $(grep -o '[a-z_0-9]*\.py' paper.html | sort -u); do case $f in fig_*) ;; *) grep -qx "$f" EXACT.list || { echo "NOT ON EXACT.list: paper cites $f"; exit 1; };; esac; done
# guard (rule feedback-papers-colour-match-app): no Platonic solid described in grey/neutral
python3 $HOME/dicto-alerts/colour_guard.py paper.html
D=2026-12-14-to-pyrochlore
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-kaleidohedra-papers}
OUT=DRAFT-to-pyrochlore.pdf
rsync -a --delete --exclude '*.pdf' --exclude 'CHECKLIST.md' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT \"Diamonds and Breathing Pyrochlores in the Uniform Honeycombs\" draft"
rsync -a $H:$R/$D/$OUT ./
