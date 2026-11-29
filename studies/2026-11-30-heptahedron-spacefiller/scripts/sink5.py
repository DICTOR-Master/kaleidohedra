# Five heptahedra sunk into a pit (30 Nov 2026, DICTO "how groups of five heptahedra sunk into those pits would look"; with Claude
# (Anthropic)). Claim tested: the pit at icosahedron vertex V is the translate by (2/3)V of the tip (at the centre O) of the five
# Cleo-Icos round the radius OV, so the five heptahedra round OV, moved out by (2/3)V, fill the pit with their uncut tips.
# Checks (LP, exact enough at 1e-9): (1) the five moved pieces fill the pit: volume of their part below the pentagon plane = pit
# volume, and they don't overlap each other; (2) they don't overlap the pitted body; (3) the groups at different pits: overlap or not.
import itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
P = (1 + 5 ** 0.5) / 2
I = []
for s1 in (1, -1):
    for s2 in (1, -1):
        I += [(0, s1, s2 * P), (s1, s2 * P, 0), (s2 * P, 0, s1)]
I = np.array(I, float) * 1.5; E = 3.0
tri = [c for c in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(I[a] - I[b]) - E) < 1e-9 for a, b in itertools.combinations(c, 2))]
O = np.zeros(3)
def hep(t):
    T = [O] + [I[k] for k in t]
    return np.array([O] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
body = [hep(t) for t in tri]
def H(V): h = ConvexHull(V); return h.equations, h.volume
def overlap(A, B):          # max r such that a ball of radius r fits in both: > 1e-7 means the interiors meet
    EA, _ = H(A); EB, _ = H(B); Eq = np.vstack([EA, EB])
    n = np.linalg.norm(Eq[:, :3], axis=1)
    res = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return res.x[3] if res.success else 0
vi = 0; V = I[vi]
group = [hep(t) + 2 / 3 * V for t in tri if vi in t]
assert len(group) == 5
# pit = pyramid with tip Q = 2V/3 and base the five points V + (I[j]-V)/3 for neighbours j
nb = [j for j in range(12) if abs(np.linalg.norm(I[j] - V) - E) < 1e-9]
pit = np.array([2 / 3 * V] + [V + (I[j] - V) / 3 for j in nb]); _, vpit = H(pit)
# part of the group inside the pit: intersect each moved piece with the pit's halfspaces
def inter_vol(A, B):
    from scipy.spatial import HalfspaceIntersection
    EA, _ = H(A); EB, _ = H(B); Eq = np.vstack([EA, EB])
    n = np.linalg.norm(Eq[:, :3], axis=1)
    res = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not res.success or res.x[3] < 1e-9: return 0.0
    hs = HalfspaceIntersection(Eq, res.x[:3]); return ConvexHull(hs.intersections).volume
filled = sum(inter_vol(g, pit) for g in group)
print(f"pit volume {vpit:.9f}; filled by the five tips {filled:.9f}")
ov_group = max(overlap(a, b) for a, b in itertools.combinations(group, 2))
ov_body = max(overlap(g, b) for g in group for b in body)
print(f"overlap within the group {ov_group:.2e}; group vs pitted body {ov_body:.2e}")
groups = {v: [hep(t) + 2 / 3 * I[v] for t in tri if v in t] for v in range(12)}
nbr = [j for j in range(1, 12) if abs(np.linalg.norm(I[j] - I[0]) - E) < 1e-9][0]
opp = [j for j in range(12) if np.linalg.norm(I[j] + I[0]) < 1e-9][0]
for name, j in (("neighbouring vertex", nbr), ("next-but-one", [k for k in range(12) if abs(np.linalg.norm(I[k] - I[0]) - E * P) < 1e-9][0])):
    print(f"group at vertex 0 vs group at {name}: max overlap radius {max(overlap(a, b) for a in groups[0] for b in groups[j]):.3f}")
ok = abs(filled - vpit) < 1e-9 and ov_group < 1e-7 and ov_body < 1e-7
print("FINAL ok (five tips fill the pit exactly, no overlaps)" if ok else "FINAL FAIL")
