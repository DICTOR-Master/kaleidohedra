import sys
import json, re
exec(open('gd_walls_study.py').read().split("out = {'pos'")[0].replace("src = open(sys.argv[1]).read()", "src = open(sys.argv[1]).read()"))
import subprocess
txt = open(sys.argv[2]).read()
NEW = eval(re.search(r':= (\[.*\])', txt).group(1).replace('(', '[').replace(')', ']'))
NEW = set(tuple(x) for x in NEW)
axI = [x[0] for x in axisIdx]
midI = [i for i in range(60) if i not in axI]
widx = {(0,1): 0, (0,2): 1, (1,2): 2}
d = json.load(open('walls.json'))
# axis matching
amap = {}
for gi, (i, a, b) in enumerate(axisIdx):
    A, B = cor(i, a), cor(i, b)
    found = []
    for j in midI:
        for (c1, c2), w in widx.items():
            C1, C2 = cor(j, c1), cor(j, c2)
            if (C1, C2) == (A, B): found.append((j, w, 'same'))
            if (C1, C2) == (B, A): found.append((j, w, 'swap'))
    amap[gi] = found
    print('axis', gi, (i, a, b), found)
# consistency: my positions vs nonEmptyWall
bad = 0
for x in d['pos']:
    wk, wc, (c1, c2) = x['wkind'], x['wcone'], x['wc']
    ci = x['cone']
    hit = x.get('hits', 0) > 0
    if wk == 'axis':
        j, w, _ = amap[[k for k, v in enumerate(axisIdx) if v[0] == wc and v[1] == c1 and v[2] == c2][0]][0]
    else:
        j, w = wc, widx[(c1, c2)]
    if ci == j:
        if hit: print('SAME CONE HIT', x['wall'], ci); bad += 1
        continue
    inNE = (j, w, ci) in NEW
    if hit != inNE: print('MISMATCH', wk, x['wall'], (j, w, ci), hit, inNE); bad += 1
print('bad', bad)
