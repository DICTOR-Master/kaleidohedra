# Extra exact decompositions: the rhombic dodecahedron (Sharp 1973) by yangmas and tetrapaks; 2-2 and 4-4 by bienao;
# the 90-degree member of Goldberg's 8-V (four tetrapaks) by yangmas.
import sys, json
sys.path.insert(0, '.')
from yunion import decompose
S = {s['id']: s['corners'] for s in json.load(open('../yangma/solids.json'))}
RD = [(x, y, z) for x in (0, 2) for y in (0, 2) for z in (0, 2)] + [(1, 1, -1), (1, 1, 3), (1, -1, 1), (1, 3, 1), (-1, 1, 1), (3, 1, 1)]
for kind in ('yangma', 'tetrapak', 'bienao'):
    r = decompose(RD, kind); print('rhombic dodecahedron (edge sqrt3):', kind, len(r) if isinstance(r, list) else r, flush=True)
for sid in ('2-2', '4-4'):
    r = decompose(S[sid], 'bienao'); print(sid, 'bienao', len(r) if isinstance(r, list) else r)
OCT = [(0, 0, 1), (0, 2, 1), (1, 1, 0), (1, 1, 2), (2, 0, 1), (2, 2, 1)]
for kind in ('yangma', 'tetrapak'):
    r = decompose(OCT, kind); print('8-V at 90 degrees:', kind, len(r) if isinstance(r, list) else r)
r = decompose(S['4-4'], 'tetrapak'); print('4-4 tetrapak', r if not isinstance(r, list) else len(r))
