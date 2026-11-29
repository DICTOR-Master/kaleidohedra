# Pilot for the Lean proof (30 Nov 2026, DICTO "start now in small ways on compute machines"; with Claude (Anthropic)).
# Question: in the exact tiling (tiling_exact.py: H0 + t and its point reflection HI0 = 4 - H0, plus t, t in the fcc lattice of
# even vectors with coordinate sum divisible by 4), is the piece containing a point a function of the four slab labels
# floor(f_i / 2), f = (x+y+z, x-y-z, -x+y-z, -x-y+z)? If yes, cover and non-overlap reduce to finite integer statements.
import itertools, random, numpy as np
from scipy.spatial import ConvexHull
T = np.array([(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)], float)
H0 = np.array([T[0]] + [2 / 3 * T[c] + 1 / 3 * T[d] for c in (1, 2, 3) for d in range(4) if d != c]); HI0 = 4 - H0
EQ = {0: ConvexHull(H0).equations, 1: ConvexHull(HI0).equations}
# every face normal of both pieces is a multiple of (+-1,+-1,+-1): check
ok_normals = all(np.allclose(np.abs(e[:3]) / np.abs(e[:3]).max(), 1) for k in EQ for e in EQ[k])
fcc = [np.array(t) for t in itertools.product(range(-8, 9, 2), repeat=3) if sum(t) % 4 == 0]
def which(x):
    out = []
    for k in (0, 1):
        for t in fcc:
            if (EQ[k][:, :3] @ (x - t) + EQ[k][:, 3] < -1e-9).all(): out.append((k, tuple(t)))
    return out
F = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float)
random.seed(1); table = {}; clash = 0; miss = 0; multi = 0
for _ in range(4000):
    x = np.array([random.uniform(-3, 3) for _ in range(3)])
    w = which(x)
    if len(w) == 0: miss += 1; continue
    if len(w) > 1: multi += 1
    lab = tuple(int(np.floor(v / 2)) for v in F @ x)
    if lab in table and table[lab] != w[0]: clash += 1
    table.setdefault(lab, w[0])
print(f"face normals all (+-1,+-1,+-1): {ok_normals}; points 4000: uncovered {miss}, in two pieces {multi}, label clashes {clash}; labels seen {len(table)}")
print("FINAL ok (piece = function of the four slab labels)" if ok_normals and miss == 0 and multi == 0 and clash == 0 else "FINAL FAIL")
