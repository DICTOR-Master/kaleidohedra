# Planes of the dodecahedron DICTO-Heptahedra hull (shells 0 and 3) as a.x = 1, for the hollow-straw check (30 Nov 2026; with
# Claude (Anthropic)). Writes /tmp/{SOLID[:4]}_hull_s{d}.json.
import json, sys, numpy as np
SOLID = sys.argv[1] if len(sys.argv) > 1 else 'dodecahedron'
from scipy.spatial import ConvexHull
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
def spawn(pieces): return [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in pieces for m in (1, 2, 3)]
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
tets = solids()[SOLID]; L = [(np.array(T, float), np.zeros(3)) for T in tets]; layers = [L]; have = {key(*p) for p in L}
for _ in range(3):
    nx = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]; have |= {key(*p) for p in nx}; layers.append(nx)
for d in (0, 3):
    pts = np.vstack([cut(list(T)) + t for Lr in layers[:d + 1] for T, t in Lr]); h = ConvexHull(pts); A = {}
    for e in h.equations: A[tuple(np.round(e[:3], 9))] = e[:3] / (-e[3])
    A = np.array(list(A.values())); json.dump(A.tolist(), open(f'/tmp/{SOLID[:4]}_hull_s{d}.json', 'w'))
    depths = sorted({round(1 / np.linalg.norm(a), 6) for a in A})
    print(f"shells {d}: {len(A)} planes, face depths {depths}")
print("FINAL ok" if len(A) > 4 else "FINAL FAIL")
