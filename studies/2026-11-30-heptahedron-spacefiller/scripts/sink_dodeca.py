# Filling the pits of the 60-piece dodecahedron body (30 Nov 2026, DICTO "try filling the pits"; with Claude (Anthropic)).
# Rule from the icosahedron (sink5.py): the pit at an outer corner X is the tip cone (at the centre O) of the pieces that contain X,
# moved out by (2/3)X; so those pieces, moved by (2/3)X, should fill it with their uncut tips. Pits: 12 face centres C (5 pieces
# each) and 20 vertices v (6 pieces each). Checks by LP and hull volumes: pit volume = volume of the moved pieces inside the pit;
# no overlap of a moved group with the body, within itself, or with other groups.
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
P = (1 + 5 ** 0.5) / 2
V = [s for s in itertools.product((1, -1), repeat=3)]
for a, b in itertools.product((1, -1), repeat=2): V += [(0, a / P, b * P), (a / P, b * P, 0), (b * P, 0, a / P)]
V = np.array(V, float) * 1.5
e = min(np.linalg.norm(V[i] - V[j]) for i in range(20) for j in range(i + 1, 20))
edges = [(i, j) for i in range(20) for j in range(i + 1, 20) if abs(np.linalg.norm(V[i] - V[j]) - e) < 1e-9]
dirs = []
for s1 in (1, -1):
    for s2 in (1, -1): dirs += [(0, s1, s2 * P), (s1, s2 * P, 0), (s2 * P, 0, s1)]
for perm in ((0, 1, 2), (1, 0, 2)):
    FCS = []
    for dvec in dirs:
        dv = np.array([dvec[k] for k in perm]); dv = dv / np.linalg.norm(dv); dd = V @ dv; idx = np.argsort(-dd)[:5]
        if abs(dd[idx[0]] - dd[idx[4]]) < 1e-9 and dd[idx[4]] - np.sort(dd)[-6] > 0.1: FCS.append(list(idx))
    if len(FCS) == 12: break
assert len(FCS) == 12
O = np.zeros(3); body = []; tets = []
for f in FCS:
    C = V[f].mean(0)
    for i, j in edges:
        if i in f and j in f:
            T = [O, C, V[i], V[j]]; tets.append(T)
            body.append(np.array([O] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x]))
EQ = [ConvexHull(b).equations for b in body]
def common(A, B, EB=None):
    Eq = np.vstack([ConvexHull(A).equations, EB if EB is not None else ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return 0.0, 0.0
    return r.x[3], ConvexHull(HalfspaceIntersection(Eq, r.x[:3]).intersections).volume
def near(A, B): return np.linalg.norm(A.mean(0) - B.mean(0)) < 4.0
corners = [V[f].mean(0) for f in FCS] + list(V)
groups = []; ok = True
for gi, X in enumerate(corners):
    idx = [k for k, T in enumerate(tets) if any(np.linalg.norm(T[m] - X) < 1e-9 for m in (1, 2, 3))]
    small = [X + (np.array(tets[k]) - X) / 3 for k in idx]          # the corners removed at X
    vs = sum(ConvexHull(s).volume for s in small)
    vin = sum(common(s, b, EQ[k])[1] for s in small for k, b in enumerate(body) if near(s, b))
    pit = vs - vin
    G = [body[k] + 2 / 3 * X for k in idx]
    filled = sum(common(g, s)[1] for g in G for s in small)
    ovb = max(common(g, b, EQ[k])[0] for g in G for k, b in enumerate(body) if near(g, b))
    ovg = max(common(a, b)[0] for a, b in itertools.combinations(G, 2))
    groups.append(G)
    good = abs(filled - pit) < 1e-7 and ovb < 1e-7 and ovg < 1e-7; ok &= good
    if gi in (0, 12) or not good:
        print(f"{'face centre' if gi < 12 else 'vertex'}: {len(idx)} pieces; pit volume {pit:.9f}, filled {filled:.9f}; overlap with body {ovb:.1e}, within group {ovg:.1e}")
cross = 0.0
for (i, A), (j, B) in itertools.combinations(enumerate(groups), 2):
    if np.linalg.norm(corners[i] - corners[j]) < 1.5 * e:
        cross = max(cross, max(common(a, b)[0] for a in A for b in B if near(a, b)) if any(near(a, b) for a in A for b in B) else 0)
print(f"largest overlap radius between groups at nearby corners: {cross:.3f}")
print("FINAL ok (every pit filled exactly, no overlap with the body)" if ok else "FINAL FAIL (some pit not filled or overlap)")
