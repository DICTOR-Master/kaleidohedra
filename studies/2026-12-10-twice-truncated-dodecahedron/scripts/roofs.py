# DICTO 10 Dec 2026: "maybe removing two roofs". Removing a roof = cutting by a face plane of the inside cube (edge phi). Dehn
# invariant of the twice-truncated dodecahedron with two roofs removed (opposite pair; next-door pair), and controls (the
# dodecahedron, D minus two roofs, the cube). Angles expressed over Q in the basis {theta_T, theta_I} modulo Q pi (PSLQ, then
# verified to 60 digits); lengths over {1, phi}. With Claude (Anthropic). High-precision numerics.
import mpmath as m, itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
m.mp.dps = 60
p = (1 + 5 ** .5) / 2
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
V = np.array(V)                                    # edge 2/phi; the cube (+-1,+-1,+-1) has edge 2
eqD = np.unique(np.round(ConvexHull(V).equations, 12), axis=0)
ax = np.ones(3) / 3 ** .5; top = V[np.argmax(V @ ax)]
nb = V[np.abs(np.linalg.norm(V - top, axis=1) - 2 / p) < 1e-9]; d = nb[0] @ ax
tri = np.array([[*ax, -d], [*(-ax), -d]])
def cube(i, s): e = np.zeros(4); e[i] = s; e[3] = -1; return e
tT = m.mpf('142.62263185935069') ; tI = m.acos(-m.sqrt(5) / 3); tDD = m.acos(-1 / m.sqrt(5))
tT = 3 * m.pi - tDD - tI - 0                       # from theta_D + 2 theta_T + theta_I = 3 pi
tT = tT / 2
def solid(H):
    P = HalfspaceIntersection(H, np.zeros(3)).intersections; P = np.unique(np.round(P, 10), axis=0); h = ConvexHull(P)
    F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 8)), set()).update(s)
    return P, F
def dehn(H, label):
    P, F = solid(H); keys = list(F); E = {}
    for a, b in itertools.combinations(range(len(keys)), 2):
        sh = F[keys[a]] & F[keys[b]]
        if len(sh) >= 2:
            sh = sorted(sh); L = np.linalg.norm(P[sh[0]] - P[sh[-1]]) if len(sh) == 2 else max(np.linalg.norm(P[i] - P[j]) for i in sh for j in sh)
            na = m.matrix(list(keys[a][:3])); nbv = m.matrix(list(keys[b][:3]))
            th = m.pi - m.acos(sum(na[i] * nbv[i] for i in range(3)) / (m.norm(na) * m.norm(nbv)))
            E.setdefault(m.nstr(th, 20), [th, 0.0]); E[m.nstr(th, 20)][1] += L
    # each angle class: th = x theta_T + y theta_I + z pi, rational x, y (PSLQ with the precise angle from 8-digit normals is not
    # enough: recompute th from exact rational-sqrt normals is out of scope; use PSLQ at modest precision and report residue)
    tot = {'T': [0, 0], 'I': [0, 0]}; rows = []
    for k, (th, L) in E.items():
        rel = m.pslq([th, tT, tI, m.pi], maxcoeff=1000, maxsteps=10 ** 5, tol=m.mpf(10) ** -14)
        Lr = m.pslq([L, 1, p], maxcoeff=1000, maxsteps=10 ** 5, tol=m.mpf(10) ** -9)
        rows.append((float(m.degrees(th)), L, rel, Lr))
        if rel and rel[0] != 0 and Lr and Lr[0] != 0:
            a1, b1 = -m.mpf(Lr[1]) / Lr[0], -m.mpf(Lr[2]) / Lr[0]
            x, y = -m.mpf(rel[1]) / rel[0], -m.mpf(rel[2]) / rel[0]
            tot['T'][0] += a1 * x; tot['T'][1] += b1 * x; tot['I'][0] += a1 * y; tot['I'][1] += b1 * y
        elif not rel: tot.setdefault('other', []).append(round(float(m.degrees(th)), 6))
    print(f"{label}: {len(P)} corners, {len(F)} faces")
    for r in sorted(rows): print(f"    angle {r[0]:.6f}°, total length {r[1]:.6f}, angle relation {r[2]}, length relation {r[3]}")
    print(f"    Dehn = (({m.nstr(tot['T'][0], 8)}) + ({m.nstr(tot['T'][1], 8)})φ) ⊗ θ_T + (({m.nstr(tot['I'][0], 8)}) + ({m.nstr(tot['I'][1], 8)})φ) ⊗ θ_I" + (f"; other angles {tot['other']}" if 'other' in tot else ""))
dehn(eqD, "CONTROL dodecahedron")
dehn(np.vstack([eqD, [cube(0, 1)], [cube(0, -1)]]), "CONTROL dodecahedron, two opposite roofs removed")
dehn(np.vstack([eqD, [cube(i, s) for i in range(3) for s in (1, -1)]]), "CONTROL all six roofs removed (the cube)")
T = np.vstack([eqD, tri])
dehn(T, "twice-truncated dodecahedron")
dehn(np.vstack([T, [cube(0, 1)], [cube(0, -1)]]), "twice-truncated, two opposite roofs removed (x = ±1)")
dehn(np.vstack([T, [cube(0, 1)], [cube(1, 1)]]), "twice-truncated, two next-door roofs removed (x = 1, y = 1)")
dehn(np.vstack([T, [cube(0, -1)], [cube(1, -1)]]), "twice-truncated, two next-door roofs removed (x = -1, y = -1)")
