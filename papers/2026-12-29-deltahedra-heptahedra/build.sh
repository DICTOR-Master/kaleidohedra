#!/bin/sh
# paper.html -> DRAFT PDF on the print host (PRINT_HOST): guards, number audit, figcheck, then print.mjs
set -e
cd "$(dirname "$0")"
# guard (13 Dec 2026): no date after today in the draft
TODAY=$(TZ=Asia/Tokyo date +%s)
for d in $(grep -oE "[0-9]{1,2} December 2026" paper.html | sort -u | tr " " "_"); do
  t=$(TZ=Asia/Tokyo date -d "$(echo $d | tr _ " ")" +%s); [ "$t" -le "$TODAY" ] || { echo "FUTURE DATE in paper.html: $d"; exit 1; }
done
# guard (DICTO 14 Dec 2026): his ideas are proposals, never questions
if grep -n -i -E "DICTO asked|DICTO wondered|DICTO's question|its questions|the questions? (on|whether)|questions? to (DICTO|us)" paper.html; then echo "QUESTION FRAMING of DICTO's ideas: write 'DICTO proposed'"; exit 1; fi
# guard (DICTO 14 Dec 2026): every check script the paper cites, except figure scripts, must be an exact one
for f in $(grep -o '[a-z_0-9]*\.py' paper.html | sort -u); do case $f in fig_*|*_exact.py) ;; *) echo "NOT EXACT: paper cites $f; cite an exact check (*_exact.py)"; exit 1;; esac; done
D=2026-12-29-deltahedra-heptahedra
H=${PRINT_HOST:?set PRINT_HOST to the print host}
R=${PRINT_DIR:-k-research/papers}
S=${STUDY_DIR:-k-research/studies/2026-12-29-deltahedra-heptahedra}
OUT=DRAFT-deltahedra-heptahedra.pdf
rsync -a --delete --exclude '*.pdf' ./ $H:$R/$D/
rsync -a ../paper.css ../dicto-logo.png ../print.mjs ../figcheck.mjs $H:$R/
ssh $H "cd ~/$R/$D && ${PY:?set PY to the python of the print host} scripts/audit_exact.py ~/$S paper.html | tail -2 | grep -q 'FINAL ok' && cd .. && node figcheck.mjs $D && LIGHT_DPI=${LIGHT_DPI:-150} node print.mjs $D $OUT 'The DICTO Heptahedra of the Deltahedra' '' 0"
rsync -a $H:$R/$D/$OUT ./
