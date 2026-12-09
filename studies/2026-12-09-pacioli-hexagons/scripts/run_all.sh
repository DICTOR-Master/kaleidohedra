#!/bin/bash
# Pacioli-hexagon study: exact stage for every kind × group (events and one generic sample per interval), in parallel; then a finer
# scan (0.0025°) of three cases as a check that the 0.01° scan missed no event. Ends FINAL ok only if every part ended FINAL ok.
cd "$(dirname "$0")"
PY=${PY:-python3}
cases=""
for k in 1 2 3 4 6; do for g in T Td Th O Oh I Ih; do cases="$cases $k:$g:ev $k:$g:gen"; done; done
n=$(echo $cases | wc -w); i=0
echo $cases | tr ' ' '\n' | xargs -P 20 -I{} bash -c 'IFS=: read k g m <<< "{}"; f=../logs/exact_k${k}_${g}$([ $m = gen ] && echo _generic).log; $0 exact.py $k $g $([ $m = gen ] && echo --generic) > $f 2>&1; echo "PROGRESS done {} $(tail -n1 $f)"' $PY
SCANTAG=_fine $PY scan.py 1,6 T,O 0.0025 > ../logs/scan_fine.log 2>&1
fails=0
for f in ../logs/exact_k*.log ../logs/scan_fine.log; do [ "$(grep -E '^FINAL' $f | tail -n1)" = "FINAL ok" ] || { echo "NOT OK: $f"; fails=$((fails+1)); }; done
$PY summary.py > ../logs/summary.log 2>&1; grep -q "^FINAL ok" ../logs/summary.log || fails=$((fails+1)); $PY compare_fine.py && [ $fails -eq 0 ] && echo "FINAL ok" || echo "FINAL FAIL ($fails logs not ok)"
