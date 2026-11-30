# Pilot (30 Nov 2026, DICTO "start a pilot for the dodecahedron: see if a suitable Aequus or Goldberg can be found to match one of
# its hulls and gaps"; with Claude (Anthropic)). Step 1: the convex hull of the dodecahedron's DICTO-Heptahedra cluster at 0..3
# shells: face count and face directions (grouped by kind). Step 2: Aequi (dice.json of the Aequi study) and Goldberg solids
# with icosahedral symmetry and the same face count, as candidate outer solids for the hollow-straw method.
import os, json, itertools, numpy as np
from scipy.spatial import ConvexHull
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
def spawn(pieces): return [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in pieces for m in (1, 2, 3)]
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
S = solids(); tets = S['dodecahedron']
L = [(np.array(T, float), np.zeros(3)) for T in tets]; layers = [L]; have = {key(*p) for p in L}
for _ in range(3):
    nx = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]; have |= {key(*p) for p in nx}; layers.append(nx)
P = (1 + 5 ** 0.5) / 2
def kinds(normals):
    Cs = [np.array(T[1], float) for T in tets]; Vs = [np.array(x, float) for T in tets for x in (T[2], T[3])]
    fd = [c / np.linalg.norm(c) for c in Cs]; vd = [v / np.linalg.norm(v) for v in Vs]
    out = {'towards a dodecahedron face': 0, 'towards a dodecahedron vertex': 0, 'other': 0}
    for n in normals:
        n = n / np.linalg.norm(n)
        if any(n @ a > 1 - 1e-6 for a in fd): out['towards a dodecahedron face'] += 1
        elif any(n @ a > 1 - 1e-6 for a in vd): out['towards a dodecahedron vertex'] += 1
        else: out['other'] += 1
    return out
res = []
for d in range(4):
    pts = np.vstack([cut(list(T)) + t for Lr in layers[:d + 1] for T, t in Lr]); h = ConvexHull(pts)
    nm = {tuple(np.round(e[:3], 6)) for e in h.equations}
    res.append((d, len(nm), kinds([np.array(n) for n in nm])))
    print(f"shells {d}: hull has {len(nm)} faces, directions {res[-1][2]}")
dice = json.load(open(os.path.expanduser('~/k-research/studies/2026-11-24-aequi-vacuus-scutoids/src/dice.json')))
counts = {}
for i, e in enumerate(dice['dice']):
    nf = e.get('N')
    if nf is None: continue
    counts.setdefault(nf, []).append(i + 1)
for d, nf, kd in res:
    print(f"shells {d}: Aequi with {nf} faces: {len(counts.get(nf, []))} (first ids {counts.get(nf, [])[:8]})")
gold = {12 + 10 * (a * a + a * b + b * b) - 10 + 10: (a, b) for a in range(0, 5) for b in range(0, a + 1) if a + b > 0}
gold = {10 * (a * a + a * b + b * b) + 2: (a, b) for a in range(0, 6) for b in range(0, a + 1) if a + b > 0}
for d, nf, kd in res:
    print(f"shells {d}: Goldberg GP{gold[nf]} has {nf} faces" if nf in gold else f"shells {d}: no Goldberg solid with {nf} faces")
print("dice.json keys:", list(dice['dice'][0].keys())[:10])
print("FINAL ok" if res else "FINAL FAIL")
