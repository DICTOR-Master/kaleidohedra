# Build the list of new solids (not in the kit's 19) with names continuing the kit's scheme, and the tiling jobs.
import sys, json
sys.path.insert(0, '.')
from yenum import shape_key
from ygold_util import similar
kit = json.load(open('../yangma/solids.json'))
K = {shape_key([tuple(p) for p in s['corners']]): s['id'] for s in kit}
cx = json.load(open('enum_yangma_complex_9.json')); ds = json.load(open('enum_yangma_dissection_9.json'))
bi = json.load(open('enum_bienao_dissection_14.json'))
cxkeys = {shape_key([tuple(p) for p in s['corners']]) for s in cx['solids']}
names = {}; out = []
for n in range(1, 10):
    known = sorted([s for s in kit if s['yangmas'] == n], key=lambda s: s['id'])
    k = len(known)
    new = sorted([s for s in ds['solids'] if s['n'] == n and shape_key([tuple(p) for p in s['corners']]) not in K],
                 key=lambda s: (shape_key([tuple(p) for p in s['corners']]) not in cxkeys, s['corners']))
    for s in new:
        nm = '%d-%d' % (n, k); k += 1
        key = shape_key([tuple(p) for p in s['corners']])
        out.append(dict(name=nm, kind='yangma', n=n, complex=key in cxkeys, corners=s['corners'], nfaces=s['nfaces'], chiral=s['chiral']))
ylist = [(s['yangmas'], [tuple(p) for p in s['corners']], s['id']) for s in kit] + [(o['n'], [tuple(p) for p in o['corners']], o['name']) for o in out]
bcount = {}
for s in sorted(bi['solids'], key=lambda s: (s['n'], s['corners'])):
    Q = [tuple(p) for p in s['corners']]
    same = [nm for n_, P, nm in ylist if 2 * n_ == s['n'] and similar(P, Q) == 1]
    k = bcount.get(s['n'], 0); bcount[s['n']] = k + 1
    out.append(dict(name='B%d-%d' % (s['n'], k), kind='bienao', n=s['n'], yangma_solid=same[0] if same else None,
                    corners=s['corners'], nfaces=s['nfaces'], chiral=s['chiral']))
json.dump(out, open('new_solids.json', 'w'), indent=0)
jobs = []
for o in out:
    if o['kind'] == 'bienao' and o['yangma_solid']: continue
    ncell = 8 * o['n'] if o['kind'] == 'yangma' else 4 * o['n']
    jobs.append([o['name'], o['corners'], ncell, 12, 20, 30])
for s in kit:
    if s['id'] in ('2-1', '4-4', '2-3'): jobs.append(['control ' + s['id'], s['corners'], 8 * s['yangmas'], 12, 20, 30])
jobs = jobs[-3:] + jobs[:-3]
json.dump(jobs, open('tile_jobs.json', 'w'))
print('new yangma solids', [(o['name'], o['complex'], o['nfaces'], len(o['corners'])) for o in out if o['kind'] == 'yangma'])
print('bienao solids', sum(1 for o in out if o['kind'] == 'bienao'), 'of which yangma solids', sum(1 for o in out if o['kind'] == 'bienao' and o['yangma_solid']))
print('jobs', len(jobs))
