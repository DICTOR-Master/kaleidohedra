# Table of all DICTO-type heptahedra of the Platonic, Catalan (7 triangle-faced) and Archimedean (11 non-snub) solids, and which
# are shared (30 Nov 2026, DICTO "are any of the heptahedra shared across shapes or groups? ... we should have a table of the
# pieces"; with Claude (Anthropic)). A piece = the tetrahedron (centre, three outer corners) cut at those corners by 1/3, so its
# shape up to scale is that tetrahedron's shape: canonical key = the six edge lengths divided by the longest, matched over all 24
# vertex orders, plus the mirror flag (chirality). Same key = same piece up to scale.
import itertools, json, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
A = open('archimedean11.py').read(); exec(A[:A.index('allok = True; summary')])
L2 = open('layer2.py').read(); exec(L2.split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
PLAT = solids()
def tkey(T):
    # T[0] is the kept corner (the centre): it stays first; only the three cut corners are permuted (1 Dec fix: the earlier key
    # permuted all four corners and so merged pieces whose kept corners differ, e.g. the octahedron piece and the cuboctahedron
    # square piece). Mirror images share a key: classes are up to similarity including reflection.
    T = [np.array(x, float) for x in T]; best = None
    for p in itertools.permutations((1, 2, 3)):
        Q = [T[0]] + [T[i] for i in p]; e = [np.linalg.norm(Q[i] - Q[j]) for i, j in itertools.combinations(range(4), 2)]; m = max(e)
        k = tuple(round(x / m, 6) for x in e); best = k if best is None or k < best else best
    return best
rows = []
REP = {}
def add(group, solid, tets, label_of):
    for T in tets:
        k = tkey(T); rows.append((group, solid, label_of(T), k))
        REP.setdefault(k, (group, solid, label_of(T), [np.array(x, float) for x in T]))
names_p = {'dodecahedron': 'D', 'icosahedron': 'I', 'cube': 'C', 'tetrahedron': 'T', 'octahedron': 'O'}
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    add('Platonic', nm, PLAT[nm], lambda T: 'face pyramid' if nm in ('icosahedron', 'tetrahedron', 'octahedron') else 'face-centre split')
for name, V in ARCH.items():
    V = np.array(sorted(V)); Cat = HalfspaceIntersection(np.c_[V, -np.ones(len(V))], np.zeros(3)).intersections
    Cat = np.array([p for i, p in enumerate(Cat) if all(np.linalg.norm(p - q) > 1e-9 for q in Cat[:i])])
    hc = ConvexHull(Cat); fac = {}
    for s, e in zip(hc.simplices, hc.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    add('Catalan', name.split(' (')[0], [[np.zeros(3)] + [Cat[i] for i in sorted(t)] for t in fac.values()], lambda T: 'face pyramid')
for name, Vs in ARCH11.items():
    V = np.array(sorted(Vs)); h = ConvexHull(V); fac = {}
    for s, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    L = min(np.linalg.norm(V[a] - V[b]) for a, b in itertools.combinations(range(len(V)), 2))
    for e, vs in fac.items():
        vs = list(vs); Cf = V[vs].mean(0); nside = len(vs)
        lab = {3: 'triangle', 4: 'square', 5: 'pentagon', 6: 'hexagon', 8: 'octagon', 10: 'decagon'}[nside]
        add('Archimedean', name, [[np.zeros(3), Cf, V[a], V[b]] for a, b in itertools.combinations(vs, 2) if abs(np.linalg.norm(V[a] - V[b]) - L) < 1e-9], lambda T, lab=lab: f'{lab} face')
# the six Catalan solids without triangle faces (1 Dec; catalan6.py: faces split through the insphere contact point)
import os, pickle
if os.path.exists('/tmp/catalan6_tets.pkl'):
    for name, tets in pickle.load(open('/tmp/catalan6_tets.pkl', 'rb')).items():
        add('Catalan', name, [[np.array(x, float) for x in T] for T in tets], lambda T: 'face split (insphere point)')
# the two snub Archimedean solids (1 Dec; vertices from snubs.py, saved to /tmp/snubs_vertices.npy)
import os
if os.path.exists('/tmp/snubs_vertices.npy'):
    for name, V in zip(['snub cube', 'snub dodecahedron'], np.load('/tmp/snubs_vertices.npy', allow_pickle=True)):
        V = np.array(V, float); h = ConvexHull(V); fac = {}
        for s_, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 7)), set()).update(s_)
        L = min(np.linalg.norm(V[a_] - V[b_]) for a_, b_ in itertools.combinations(range(len(V)), 2))
        for vs in fac.values():
            vs = sorted(vs); lab = {3: 'triangle', 4: 'square', 5: 'pentagon'}[len(vs)]
            if len(vs) == 3: add('Archimedean (snub)', name, [[np.zeros(3)] + [V[i] for i in vs]], lambda T, lab=lab: f'{lab} face')
            else:
                Cf = V[vs].mean(0)
                add('Archimedean (snub)', name, [[np.zeros(3), Cf, V[a_], V[b_]] for a_, b_ in itertools.combinations(vs, 2) if abs(np.linalg.norm(V[a_] - V[b_]) - L) < 1e-7], lambda T, lab=lab: f'{lab} face')
# Penrose halves and the regular-tetrahedron piece (credited)
def unit2(v): v = np.array(v, float); return v / np.linalg.norm(v) * 2.0
for nm, E in (('prolate golden rhombohedron', [unit2((0, 1, P)), unit2((1, P, 0)), unit2((P, 0, 1))]), ('oblate golden rhombohedron', [unit2((0, 1, P)), unit2((P, 0, -1)), unit2((-1, -P, 0))])):
    add('Penrose (3D)', nm, [[np.zeros(3)] + [1.5 * e for e in E]], lambda T: 'half (hexagonal cut)')
add('Regular tetrahedron', 'regular tetrahedron', [[np.zeros(3), np.array([3., 3, 0]), np.array([3., 0, 3]), np.array([0., 3, 3])]], lambda T: 'corner kept, three cut')
# distinct pieces per (group, solid, label)
from collections import OrderedDict, defaultdict
pieces = OrderedDict()
for g, s, lab, k in rows: pieces.setdefault((g, s, lab, k), 0); pieces[(g, s, lab, k)] += 1
bykey = defaultdict(list)
for (g, s, lab, k), n in pieces.items(): bykey[k].append((g, s, lab, n))
ids = {k: i + 1 for i, k in enumerate(sorted(bykey, key=lambda k: min(r[0] + r[1] for r in bykey[k])))}
shared = {k: v for k, v in bykey.items() if len({(r[0], r[1]) for r in v}) > 1}
KNOWN = {}
for (g, s_, lab, k), n_ in pieces.items():
    if g == 'Regular tetrahedron': KNOWN[k] = 'known (Conway-Torquato)'
    if g == 'Platonic' and s_ == 'octahedron': KNOWN[k] = 'half cube, known (Steinhaus)'
    if g == 'Platonic' and s_ == 'icosahedron': KNOWN[k] = 'prolate rhombohedron half (check Hafner-Budin)'
status = lambda k: KNOWN.get(k, 'not found stated')
out = [dict(piece=ids[k], group=g, solid=s, source=lab, count=n, edges_over_longest=list(k), shared_with=[f"{r[0]} {r[1]}" for r in bykey[k] if (r[0], r[1]) != (g, s)], status=status(k))
       for (g, s, lab, k), n in pieces.items()]
json.dump(out, open('/tmp/piece_table.json', 'w'), indent=1)
import pickle; pickle.dump({ids[k]: v for k, v in REP.items()}, open('/tmp/piece_reps.pkl', 'wb'))   # one tetrahedron per piece (kept corner first)
print(f"distinct pieces (up to scale): {len(bykey)}; rows: {len(pieces)}; shared across solids: {len(shared)}")
for k, v in shared.items(): print(f"  piece {ids[k]} shared by: " + '; '.join(f'{r[0]} {r[1]} ({r[2]}, {r[3]})' for r in v))
print(f"possibly new (not found stated): {sum(1 for k in bykey if k not in KNOWN)} of {len(bykey)}")
print("FINAL ok" if len(bykey) > 10 else "FINAL FAIL")
