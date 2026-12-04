#!/bin/bash
# gap L31 job: polish (numerical proposals), exact build + Vacuus for all 92 Johnson solids; solids whose field is not
# found at 400 digits are redone at 1500; J84-J90 again at 8000 digits; verdict (verify.py prints the job's FINAL line).
cd ~/k-research/studies/2026-12-04-gap-L31 || exit 1
P=${PYTHON:-python3}
rm -f data/exact-[0-3].json data/exact-retry.json data/exact-hi.json data/exact-all.json
pids=""
for k in 0 1 2 3; do
  js=$(seq 1 92 | awk -v k=$k '$1%4==k' | tr '\n' ' ')
  ( taskset -c $((20+k)) $P scripts/polish.py 400 data/polish400-$k.json $js && \
    DMAX=24 taskset -c $((20+k)) $P scripts/exact_vacuus.py data/polish400-$k.json data/exact-$k.json 370 $js ) &
  pids="$pids $!"
done
wait $pids
retry=$($P -c "
import json
bad = []
for k in range(4):
    for j, r in json.load(open(f'data/exact-{k}.json')).items():
        if 'error' in r and int(j) not in range(84, 91): bad.append(j)
print(' '.join(sorted(bad, key=int)))
")
echo "retry at 1500 digits: $retry"
pids=""
if [ -n "$retry" ]; then
  ( taskset -c 21 $P scripts/polish.py 1500 data/polish1500.json $retry && \
    taskset -c 21 $P scripts/exact_vacuus.py data/polish1500.json data/exact-retry.json 1450 $retry ) &
  pids="$pids $!"
fi
( taskset -c 20 $P scripts/polish.py 8000 data/polish8000.json 84 85 86 87 88 89 90 && \
  taskset -c 20 $P scripts/exact_vacuus.py data/polish8000.json data/exact-hi.json 7950 84 85 86 87 88 89 90 ) &
pids="$pids $!"
wait $pids
$P -c "
import json, os
out = {}
for k in range(4): out.update(json.load(open(f'data/exact-{k}.json')))
if os.path.exists('data/exact-retry.json'): out.update(json.load(open('data/exact-retry.json')))
json.dump(out, open('data/exact-all.json', 'w'), indent=1)
print('merged', len(out))
"
$P scripts/verify.py data/exact-all.json data/exact-hi.json
