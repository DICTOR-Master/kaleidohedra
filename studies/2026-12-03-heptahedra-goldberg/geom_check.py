# Geometric control (DICTO 3 Dec "yes do the geometric check"): the real pieces of the dodecahedron (and icosahedron) build, skins 0-1,
# in true coordinates; every pair of pieces of one skin that lie on a common face plane (opposite sides) is clipped in that plane and
# the overlap area measured (floating point; areas are either 0 to 1e-9 or far from it, margins printed). Compare with the model of
# skin_cages.py: bonds = pentagon-on-pentagon contacts must be exactly the model's bonds; any other contact is listed by face kinds.
# With Claude (Anthropic).
import sys, itertools, math, collections
import os
sys.argv = ["x"]; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "skin_cages.py")).read().split("ok = True")[0])
import numpy as np
def piece(X, cell, up):
    a = [np.array(x) * 2 / 3 for x in X]; M = np.array(a).T           # point = M s
    n = np.array(cell, float)
    # half-spaces in s: n_i <= s_i <= n_i + 1, and sum(s - n) <= 3/2 (up) or >= 3/2 (window)
    H = []
    for i in range(3):
        e = np.zeros(3); e[i] = 1
        H.append((-e, -n[i], f"low{i}")); H.append((e, n[i] + 1, f"high{i}"))
    one = np.ones(3); H.append((one if up else -one, (n.sum() + 1.5) if up else -(n.sum() + 1.5), "hex"))
    V = []
    for i, j, k in itertools.combinations(range(len(H)), 3):
        A = np.array([H[i][0], H[j][0], H[k][0]]); b = np.array([H[i][1], H[j][1], H[k][1]])
        if abs(np.linalg.det(A)) < 1e-12: continue
        s = np.linalg.solve(A, b)
        if all(h[0] @ s <= h[1] + 1e-9 for h in H) and not any(np.allclose(s, v) for v in V): V.append(s)
    faces = []
    Minv = np.linalg.inv(M)
    for h in H:
        on = [v for v in V if abs(h[0] @ v - h[1]) < 1e-9]
        if len(on) < 3: continue
        P = [M @ v for v in on]
        nw = Minv.T @ h[0]; nw = nw / np.linalg.norm(nw); off = nw @ P[0]        # world plane nw.x = off, outward
        faces.append((nw, off, P))
    return faces
def order(P, nw):
    c = sum(P) / len(P); u = P[0] - c; u /= np.linalg.norm(u); v = np.cross(nw, u)
    return sorted(P, key=lambda p: math.atan2((p - c) @ v, (p - c) @ u)), u, v, c
def clip_area(P, Q, nw):
    P, u, v, c = order(P, nw); Q, _, _, _ = order(Q, -nw)
    to2 = lambda p: np.array([(p - c) @ u, (p - c) @ v])
    poly = [to2(p) for p in P]; clipper = [to2(q) for q in Q]
    area = lambda R: 0.5 * sum(R[i][0] * R[(i + 1) % len(R)][1] - R[(i + 1) % len(R)][0] * R[i][1] for i in range(len(R)))
    if area(clipper) < 0: clipper = clipper[::-1]
    if area(poly) < 0: poly = poly[::-1]
    out = poly
    for i in range(len(clipper)):
        A, B = clipper[i], clipper[(i + 1) % len(clipper)]; inp = out; out = []
        if not inp: break
        side = lambda p: (B[0] - A[0]) * (p[1] - A[1]) - (B[1] - A[1]) * (p[0] - A[0])
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]; sp, sq = side(p), side(q)
            if sp >= 0: out.append(p)
            if (sp >= 0) != (sq >= 0): t = sp / (sp - sq); out.append(p + t * (q - p))
    return abs(area(out)) if len(out) >= 3 else 0.0
ok = True
for name in ("D", "I"):
    T = tetrahedra(name)
    for d in (0, 1):
        G, _, _ = skin_graph(name, d)
        P = {}
        for t, X in enumerate(T):
            for n in itertools.product(range(d + 1), repeat=3):
                if sum(n) == d: P[("U", t, n)] = piece(X, n, True)
                if sum(n) == d - 1: P[("W", t, n)] = piece(X, n, False)
        keys = list(P); found = collections.Counter(); bonds = set(); margin = [1e9, 0.0]
        for p, q in itertools.combinations(keys, 2):
            for (n1, o1, F1) in P[p]:
                for (n2, o2, F2) in P[q]:
                    if np.linalg.norm(n1 + n2) > 1e-7 or abs(o1 + o2) > 1e-7: continue
                    A = clip_area(F1, F2, n1)
                    if A > 1e-6:
                        kind = tuple(sorted((len(F1), len(F2)))); found[kind] += 1; margin[0] = min(margin[0], A)
                        if kind == (5, 5): bonds.add(frozenset((p, q)))
                    else: margin[1] = max(margin[1], A)
        model = {frozenset(e) for e in G.edges()}
        same = bonds == model
        print(f"{name} skin {d}: {len(keys)} pieces; contacts by face kinds (sides of the two faces): {dict(found)}; "
              f"pentagon-pentagon contacts = model bonds: {same} ({len(bonds)} vs {len(model)}); smallest positive area {margin[0]:.4f}, largest zero {margin[1]:.1e}")
        ok = ok and same
print("FINAL ok" if ok else "FINAL FAIL")
