# How much of its convex hull does each heptahedra build fill after 0, 1, 2, 3 shells? (1 Dec 2026, DICTO "yes the 3-shell hulls too
# please"; with Claude (Anthropic)). Build = body + shells 1..d grown as in shells_any.py / shells_deep.py (non-overlap and counts
# checked there); pieces: 1 + 3 + 6 + 10 = 20 x body at d = 3. Fill = total piece volume / convex hull volume. Numerical.
import sys, numpy as np
from scipy.spatial import ConvexHull
ARGS = sys.argv[1:]; sys.argv = ['x', '0']; src = open('shells_any.py').read(); exec(src[:src.index('D = int(sys.argv[1])')])
L2 = open('layer2.py').read(); exec(L2.split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
DMAX = int(ARGS[0]) if ARGS else 3; ONLY = ARGS[1:]; RES = []
def run(name, tets):
    if ONLY and name not in ONLY: return
    L0 = [(np.array(T, float), np.zeros(3)) for T in tets]; layers = [L0]; have = {key(*p) for p in L0}
    vol = lambda T: abs(np.linalg.det(np.array([T[1] - T[0], T[2] - T[0], T[3] - T[0]]))) / 6 * 8 / 9
    out = []
    for d in range(DMAX + 1):
        if d:
            nx = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]; have |= {key(*p) for p in nx}; layers.append(nx)
        allp = [p for Lr in layers for p in Lr]
        V = sum(vol(p[0]) for p in allp); H = ConvexHull(np.vstack([cut(list(p[0])) + p[1] for p in allp])).volume
        out.append(100 * V / H)
    RES.append(out); print(f"{name:28s} " + "  ".join(f"d{d} {x:7.3f}%" for d, x in enumerate(out)), flush=True)
S = solids()
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']: run(nm, S[nm])
for k in ARCH: run(k.split(' (')[0], cat_tets(k.split(' (')[0]))
for k in ARCH11: run(k, arch_tets(k))
print("FINAL ok" if len(RES) == (len(ONLY) or 23) and all(0.5 < x / 100 <= 1 + 1e-9 for r in RES for x in r) else "FINAL FAIL")
