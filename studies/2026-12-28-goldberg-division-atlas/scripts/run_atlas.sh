#!/bin/bash
# one atlas.py per parent, in parallel, each to its own file; then the unmatched-rows summary over all
cd "$(dirname "$0")"; mkdir -p ../results/atlas
printf '%s\n' "14-I" "pencil cube" "ten-of-diamonds" "16-I" "11-faced half of 16-I" "12-II" "12-II-0" "12-V" "12-V-0" "symmetric hexagonal prism" |
  xargs -P 10 -I{} sh -c '${PY:-python3} -u atlas.py "{}" > "../results/atlas/$(echo {} | tr " " _).out" 2>&1'
cat ../results/atlas/*.out
python3 - <<'PY'
import glob,re,sys
sys.path.insert(0,'.'); import targets
T=targets.load(); forms=set()
for f in glob.glob('../results/atlas/*.out'):
    for l in open(f):
        m=re.match(r'\s+1/\d+\s+F\d+ E\d+ (\S+)',l)
        if m: forms.add(m.group(1))
print('== ALL PARENTS: printed rows matched by no division:', ', '.join(s for s,(e,fm) in T.items() if fm not in forms))
print('FINAL ok' if forms else 'FINAL FAIL')
PY
