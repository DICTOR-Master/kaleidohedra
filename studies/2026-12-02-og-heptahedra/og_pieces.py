# DICTO 2 Dec 2026: "if you build any shape in this way it becomes a space filler, the OG for instance" -> "yes compute it for the OG".
# The DICTO Ogdoecontahedron (app shape DICTO_SC_OGDOECONTAHEDRON, 102 corners, 20 hexagons, 60 four-sided faces), cut from its
# centre into tetrahedra, each tetrahedron cut at its three outer corners by a third (#126): how many kinds of piece? With Claude
# (Anthropic). Two cuttings: (a) centre, face centre, two ends of an edge (as the cube and dodecahedron in #126); (b) the four-sided
# faces split along their symmetry diagonal into two triangles (fewer pieces), hexagons as in (a).
# Kinds: two pieces are the same kind when their tetrahedra match with the kept corner at the centre (all six edge lengths in a
# matching order, checked over all corner matchings); mirror images counted separately (sign of the volume in the matched order).
# Checks: faces flat; centre strictly inside (every face plane on the far side); total tetrahedron volume = OG volume; body = 8/9.
import json, itertools, numpy as np
from scipy.spatial import ConvexHull
D = json.load(open('og.json')); V = np.array(D['vertices'], float); F = D['faces']
c = V.mean(0); print("centre of corners:", np.round(c, 12))
flat = max(abs(np.linalg.det(np.array([V[f[1]] - V[f[0]], V[f[2]] - V[f[0]], V[f[k]] - V[f[0]]]))) for f in F for k in range(3, len(f)))
inside = all(np.dot(np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]), V[f[0]] - c) != 0 for f in F)
hull = ConvexHull(V); print(f"faces flat (max det {flat:.1e}); convex hull volume {hull.volume:.9f}; faces {len(F)}: sizes {sorted(set(len(f) for f in F))}")
for n in (4, 6):
    f = next(f for f in F if len(f) == n); P = V[f]
    sides = [np.linalg.norm(P[i] - P[(i + 1) % n]) for i in range(n)]
    angs = [np.degrees(np.arccos(np.dot(P[i - 1] - P[i], P[(i + 1) % n] - P[i]) / np.linalg.norm(P[i - 1] - P[i]) / np.linalg.norm(P[(i + 1) % n] - P[i]))) for i in range(n)]
    print(f"a {n}-sided face: sides {np.round(sides, 6).tolist()}, angles {np.round(angs, 3).tolist()}")
O = c
def tets(cut):
    out = []
    for f in F:
        P = [V[i] for i in f]; fc = np.mean(P, 0)
        if cut == 'b' and len(f) == 4:
            # the symmetry diagonal of the four-sided face: the one whose two halves are mirror images (equal side pairs)
            d = [np.linalg.norm(P[i] - P[(i + 1) % 4]) for i in range(4)]
            k = 0 if abs(d[0] - d[3]) < 1e-9 and abs(d[1] - d[2]) < 1e-9 else 1   # kite axis through corner k and k+2
            out += [(O, P[k], P[k + 1], P[(k + 2) % 4]), (O, P[k], P[(k + 2) % 4], P[(k + 3) % 4])]
        else:
            for i in range(len(f)): out.append((O, fc, P[i], P[(i + 1) % len(f)]))
    return out
vol = lambda t: np.linalg.det(np.array([t[1] - t[0], t[2] - t[0], t[3] - t[0]])) / 6
def key(t):
    # kept corner O fixed; try the 6 orders of the three outer corners: lexicographically smallest edge list, and the volume sign
    best = None
    for p in itertools.permutations([1, 2, 3]):
        Q = [t[0]] + [t[i] for i in p]
        e = tuple(round(float(np.linalg.norm(Q[i] - Q[j])), 7) for i, j in ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)))
        sg = 1 if vol(Q) > 0 else -1
        if best is None or e < best[0]: best = (e, sg)
    return best
for cut in ('a', 'b'):
    T = tets(cut); tot = sum(abs(vol(t)) for t in T)
    kinds = {}
    for t in T: e, sg = key(t); kinds.setdefault(e, {1: 0, -1: 0})[sg] += 1
    print(f"cutting ({cut}): {len(T)} tetrahedra, volume sum {tot:.9f} (OG {hull.volume:.9f}), body {8 / 9 * tot:.6f} = 8/9; kinds of piece:")
    for e, cnt in kinds.items():
        print(f"   edges {e}: {cnt[1]} of one hand, {cnt[-1]} of the other" + (" (mirror pair)" if cnt[1] and cnt[-1] else ""))
    nk = len(kinds); nh = sum((1 if v[1] else 0) + (1 if v[-1] else 0) for v in kinds.values())
    print(f"   -> {nk} shapes up to mirror image, {nh} counting mirror images apart")
ok = flat < 1e-9 and inside
print('FINAL ok' if ok else 'FINAL FAIL')
