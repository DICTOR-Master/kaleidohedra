# The seven triangle-faced Catalan solids (30 Nov 2026, DICTO "can we apply the heptahedron logic to ... Archimedean and Catalan";
# "start now cheaply"; with Claude (Anthropic)). Each Catalan = polar of an Archimedean solid; face-transitive, so its centre-to-face
# pyramids are congruent tetrahedra: ONE heptahedron per solid. Per solid: check one piece shape (all pyramids congruent), body
# flat or pitted, every pit filled exactly by the pieces moved out by (2/3)X with no overlap, and the hull's face count.
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
P = (1 + 5 ** 0.5) / 2; R2 = 2 ** 0.5
def perms_signs(t, even=False, signs_even=False):
    out = set()
    for p in itertools.permutations(range(3)):
        if even and sum(1 for i in range(3) for j in range(i + 1, 3) if p[i] > p[j]) % 2: continue
        v = [t[p[i]] for i in range(3)]
        for s in itertools.product((1, -1), repeat=3):
            if signs_even and s.count(-1) % 2: continue
            out.add(tuple(round(s[i] * v[i], 12) for i in range(3)))
    return out
ARCH = {
 'triakis tetrahedron (truncated tetrahedron)': perms_signs((3, 1, 1), signs_even=True),
 'tetrakis hexahedron (truncated octahedron)': perms_signs((0, 1, 2)),
 'triakis octahedron (truncated cube)': perms_signs((R2 - 1, 1, 1)),
 'disdyakis dodecahedron (truncated cuboctahedron)': perms_signs((1, 1 + R2, 1 + 2 * R2)),
 'pentakis dodecahedron (truncated icosahedron)': perms_signs((0, 1, 3 * P), even=True) | perms_signs((1, 2 + P, 2 * P), even=True) | perms_signs((P, 2, P ** 3), even=True),
 'triakis icosahedron (truncated dodecahedron)': perms_signs((0, 1 / P, 2 + P), even=True) | perms_signs((1 / P, P, 2 * P), even=True) | perms_signs((P, 2, P + 1), even=True),
 'disdyakis triacontahedron (truncated icosidodecahedron)': perms_signs((1 / P, 1 / P, 3 + P), even=True) | perms_signs((2 / P, P, 1 + 2 * P), even=True) | perms_signs((1 / P, P * P, -1 + 3 * P), even=True) | perms_signs((2 * P - 1, 2, 2 + P), even=True) | perms_signs((P, 3, 2 * P), even=True),
}
WANT = [12, 24, 24, 48, 60, 60, 120]
def cut(T): return np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def common(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return 0.0, 0.0
    return r.x[3], ConvexHull(HalfspaceIntersection(Eq, r.x[:3]).intersections).volume
def near(A, B): return np.linalg.norm(A.mean(0) - B.mean(0)) < 2.5 * max(np.linalg.norm(A - A.mean(0), axis=1).max(), 1e-9) + 1e-9
allok = True
for (name, V), want in zip(ARCH.items(), WANT):
    V = np.array(sorted(V)); ok_v = len(V) == want
    # edges of the Archimedean solid all equal?
    h = ConvexHull(V); E = {tuple(sorted((a, b))) for s in h.simplices for a, b in itertools.combinations(s, 2)}
    L = sorted(np.linalg.norm(V[a] - V[b]) for a, b in E); emin = L[0]
    uniform = all(abs(np.linalg.norm(V[a] - V[b]) - emin) < 1e-9 or np.linalg.norm(V[a] - V[b]) > emin * 1.2 for a, b in E)
    # Catalan = polar: {x : v.x <= 1}
    Cat = HalfspaceIntersection(np.c_[V, -np.ones(len(V))], np.zeros(3)).intersections
    Cat = np.array([p for i, p in enumerate(Cat) if all(np.linalg.norm(p - q) > 1e-9 for q in Cat[:i])])
    hc = ConvexHull(Cat); fac = {}
    for s, e in zip(hc.simplices, hc.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    tri = [sorted(v) for v in fac.values()]
    if any(len(t) != 3 for t in tri): print(name, 'faces not all triangles'); allok = False; continue
    O = np.zeros(3); tets = [[O] + [Cat[i] for i in t] for t in tri]
    sig = lambda T: tuple(sorted(np.round([np.linalg.norm(T[i] - T[j]) for i, j in itertools.combinations(range(4), 2)], 7)))
    one_shape = len({sig(T) for T in tets}) == 1
    body = [cut(T) for T in tets]; hb = ConvexHull(np.vstack(body)); vb = sum(ConvexHull(b).volume for b in body)
    corners = []
    for T in tets:
        for m in (1, 2, 3):
            if not any(np.linalg.norm(T[m] - c) < 1e-9 for c in corners): corners.append(T[m])
    kinds = set(); fill_ok = True
    for X in corners:
        tip = X / 1.5 * 1.0 * 0 + X + (O - X) / 3
        d = hb.equations[:, :3] @ tip + hb.equations[:, 3]
        kinds.add('pit' if (d < -1e-9).all() else ('flat' if abs(d).min() < 1e-9 else 'bump'))
        idx = [k for k, T in enumerate(tets) if any(np.linalg.norm(T[m] - X) < 1e-9 for m in (1, 2, 3))]
        small = [X + (np.array(tets[k]) - X) / 3 for k in idx]
        pit = sum(ConvexHull(s).volume for s in small)
        G = [body[k] + 2 / 3 * X for k in idx]
        filled = sum(common(g, s)[1] for g in G for s in small)
        ovb = max(common(g, b)[0] for g in G for b in body if near(g, b))
        fill_ok &= abs(filled - pit) < 1e-8 and ovb < 1e-7
    hull_faces = len({tuple(np.round(e[:3], 7)) for e in hb.equations})
    good = ok_v and uniform and one_shape and fill_ok; allok &= good
    print(f"{name}: Archimedean vertices {len(V)} (ok {ok_v}, uniform edges {uniform}); Catalan faces {len(tri)}; one heptahedron shape: {one_shape}; "
          f"body {'convex' if abs(hb.volume - vb) < 1e-9 else 'pitted'} (corners {sorted(kinds)}); pits filled exactly: {fill_ok}; hull faces {hull_faces}", flush=True)
print("FINAL ok" if allok else "FINAL FAIL")
