# DICTO · dictospheres.com — which hexagonal plane sections of the regular dodecahedron (Euclid's roofs, cube edge 2) are there, among
# (a) every plane through three corners (central or not) and (b) every central plane perpendicular to a rotation axis of the
# dodecahedron (its 15 two-fold, 10 three-fold and 6 five-fold axes; only genuine symmetry axes).
# Exact in Q(√5). Groups the hexagons by congruence and by plane family; the five kinds of the Pacioli-hexagon study must appear.
# With Claude (Anthropic).
import itertools, json, os, sys
from collections import defaultdict
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from field import K, PHI, IPHI, vec, sub, dot, cross
from dodeca import V, section, poly_key, poly_sym, angles_deg, sides2

def norm_plane(n, d):
    k = next(x for x in n if not x.iszero()); inv = K(1) / k
    n2 = [x * inv for x in n]; d2 = d * inv
    return tuple(x.v for x in n2), d2.v

planes = {}
for a, b, c in itertools.combinations(range(20), 3):
    n = cross(sub(V[b], V[a]), sub(V[c], V[a]))
    if all(x.iszero() for x in n): continue
    key = norm_plane(n, dot(n, V[a]))
    planes.setdefault(key, (n, dot(n, V[a]), 'through corners'))
print('distinct planes through >= 3 corners:', len(planes))

# rotation axes of the dodecahedron: edge midpoints 2-fold, corners 3-fold, face centres 5-fold
mids = []
from dodeca import EDGES
axes = {}
def addax(v, name):
    if all(x.iszero() for x in v): return
    key = norm_plane(v, K(0))
    axes.setdefault(key, (v, name))
for i, j in EDGES: addax([V[i][k] + V[j][k] for k in range(3)], 'Ih 2-fold')
for v in V: addax(v, 'Ih 3-fold')
# face centres: the 12 pentagons = sets of 5 corners at distance pattern; face normal direction = sum of its 5 corners
import itertools as it
nb = defaultdict(set)
for i, j in EDGES: nb[i].add(j); nb[j].add(i)
faces = set()
for i in range(20):
    for j in nb[i]:
        for k in nb[i]:
            if k <= j: continue
            n = cross(sub(V[j], V[i]), sub(V[k], V[i]))
            f = frozenset(t for t in range(20) if dot(n, sub(V[t], V[i])).iszero())
            if len(f) == 5: faces.add(f)
assert len(faces) == 12
for f in faces: addax([sum((V[t][k] for t in f), K(0)) for k in range(3)], 'Ih 5-fold')
nIh = len(axes); assert nIh == 31, nIh
print('axes:', defaultdict(int, {nm: sum(1 for _, x in axes.values() if x == nm) for nm in set(x for _, x in axes.values())}))
for key, (v, nm) in axes.items():
    pk = norm_plane(v, K(0))
    if pk in planes: planes[pk] = (planes[pk][0], planes[pk][1], planes[pk][2] + ' + central ⊥ ' + nm)
    else: planes[pk] = (v, K(0), 'central ⊥ ' + nm)

kinds = defaultdict(list)
for key, (n, d, how) in planes.items():
    P, on = section(n, d)
    if P is None or len(P) != 6: continue
    kinds[poly_key(P)].append((n, d, how, len(on), P))

out = []
for key, lst in sorted(kinds.items(), key=lambda kv: -len(kv[1])):
    n, d, how, non, P = lst[0]
    s2 = sides2(P); ang = angles_deg(P); sym = poly_sym(P)
    hows = sorted(set(x[2] for x in lst)); central = sorted(set(x[1].iszero() for x in lst))
    nlong = None
    rec = {'planes': len(lst), 'corners_on_plane': sorted(set(x[3] for x in lst)), 'central': central, 'found_by': hows,
           'sides2': [repr(x) for x in s2], 'angles': [round(a, 4) for a in ang], 'sym_order': sym[0], 'rot_order': sym[1],
           'normal_example': [repr(x) for x in n], 'offset_example': repr(d)}
    out.append(rec)
    print(f"{len(lst):3d} planes | corners on plane {rec['corners_on_plane']} | central {central} | symmetry order {sym[0]} (rotations {sym[1]}) |"
          f" sides² {rec['sides2']} | angles {rec['angles']} | {hows}")
json.dump(out, open(os.path.join(HERE, '..', 'logs', 'sections.json'), 'w'), indent=1)

# the five kinds of the study must be among them
def has(s2set, angs):
    for r in out:
        if sorted(r['sides2']) == sorted(s2set) and all(abs(a - b) < 1e-3 for a, b in zip(sorted(r['angles']), sorted(angs))): return r
known = {
 'kind 1 truncated triangle': (['4', '4', '4'] + [repr((2 * IPHI) * (2 * IPHI))] * 3, [120] * 6),
 'kind 2 regular hexagon': ([repr(PHI * PHI)] * 6, [120] * 6),
}
ok = True
for nm, (s, a) in known.items():
    r = has(s, a); print(nm, 'found' if r else 'MISSING', r['planes'] if r else ''); ok &= r is not None
print('hexagon congruence classes:', len(out))
from pacioli import controls
ok &= controls()
print('FINAL ok' if ok else 'FINAL FAIL')
