"""7-VII step 3 (12 Dec 2026; with Claude (Anthropic)): the vertex stars of the block-2 tiling round P and Q, float, for
the chart generator. Frame of t7_frame.py: cell motions m0 = id, m1 = h (X, Y) -> (-X, 2 q0 - Y), m2 = g (X + a, -Y),
m3 = h g (-X - a, 2 q0 + Y); lattice (2a, 0), (0, 4 q0); copies m_k(P) + L and m_k(Q) + L. For each corner of P and Q:
the copies having it as a corner (and any copy with it inside a side: edge-to-edge test), listed in turning order, with the
corner letter of each copy. For each side of P and Q: the copy across. Same structure at t = 0.1, 0.25, 0.4 (members);
pass: edge-to-edge, every corner's angles add to 2 pi, the structure (copy labels) the same at all three t. FINAL ok."""
import math, cmath
def data(t):
    P = [(t**6 - 29*t**4 + 3*t**2 + 1, -t*(t**2 + 1)*(t**4 + 14*t**2 - 3)), (7*t**6 - 19*t**4 + 5*t**2 - 1, t*(t**2 + 1)*(t**4 - 10*t**2 + 5)),
         (-3*t**6 - 25*t**4 + 7*t**2 - 3, -t*(t**2 - 3)*(t**2 + 1)**2), (-t**6 - 35*t**4 - 3*t**2 - 1, t*(t**2 + 1)*(t**4 + 14*t**2 - 3)),
         (-t**6 - 19*t**4 + 13*t**2 - 1, t*(t**2 - 3)*(t**2 + 1)**2)]
    Q = [(3*t**6 + 25*t**4 - 7*t**2 + 3, t*(t**6 + 15*t**4 - 37*t**2 + 13)), (-7*t**6 + 19*t**4 - 5*t**2 + 1, -t*(t**6 - 25*t**4 + 27*t**2 - 11)),
         (7*t**6 - 19*t**4 + 5*t**2 - 1, t*(t**2 + 1)*(t**4 - 10*t**2 + 5)), (t**6 - 29*t**4 + 3*t**2 + 1, -t*(t**2 + 1)*(t**4 + 14*t**2 - 3)),
         (t**6 - 13*t**4 + 19*t**2 + 1, -t*(t**2 - 3)*(t**2 + 1)**2)]
    a = -2 * (t**2 + 1)**3; q0 = 8 * t * (t - 1)**2 * (t + 1)**2
    return [complex(*p) for p in P], [complex(*p) for p in Q], a, q0
def cell(k, z, a, q0):
    x, y = z.real, z.imag
    return [complex(x, y), complex(-x, 2*q0 - y), complex(x + a, -y), complex(-x - a, 2*q0 + y)][k]
def copies(t, R=2):
    P, Q, a, q0 = data(t)
    out = {}
    for k in range(4):
        for nm, T in (('P', P), ('Q', Q)):
            for i in range(-R, R + 1):
                for j in range(-R, R + 1):
                    out[(k, nm, i, j)] = [cell(k, z, a, q0) + complex(2*a*i, 4*q0*j) for z in T]
    return out, P, Q
def stars(t):
    cps, P, Q = copies(t)
    scale = max(abs(z) for z in P)
    tol = 1e-9 * scale
    res = {}; e2e = True
    for nm, T in (('P', P), ('Q', Q)):
        for ci, v in enumerate(T):
            around = []
            for key, X in cps.items():
                for m, z in enumerate(X):
                    if abs(z - v) < tol:
                        # cone: from next edge direction to previous edge direction (ccw interior if X ccw)
                        d1 = X[(m + 1) % 5] - z; d0 = X[(m - 1) % 5] - z
                        orient = sum((X[r].conjugate() * X[(r + 1) % 5]).imag for r in range(5))
                        if orient < 0: d1, d0 = d0, d1
                        ang = (cmath.phase(d0 / d1)) % (2 * math.pi)
                        around.append((cmath.phase(d1) % (2 * math.pi), key, 'ABCDE'[m], ang))
                # corner inside a side of X?
                for m in range(5):
                    p0, p1 = X[m], X[(m + 1) % 5]
                    if abs(p0 - v) > tol and abs(p1 - v) > tol:
                        u = (v - p0) / (p1 - p0)
                        if abs(u.imag) * abs(p1 - p0) < tol and 0 < u.real < 1: e2e = False
            around.sort()
            res[(nm, 'ABCDE'[ci])] = ([(k, l) for _, k, l, _ in around], sum(x[3] for x in around))
    return res, e2e
ok = True
base = None
for t in (0.1, 0.25, 0.4):
    res, e2e = stars(t)
    sums = all(abs(sm - 2 * math.pi) < 1e-7 for _, sm in res.values())
    lab = {k: v[0] for k, v in res.items()}
    print(f't = {t}: edge-to-edge {e2e}, angle sums 2 pi {sums}')
    ok &= e2e and sums
    if base is None:
        base = lab
        for k, v in lab.items(): print('  ', k, v)
    else:
        same = lab == base
        print('   same copy structure as t = 0.1:', same); ok &= same
print('FINAL ok' if ok else 'FINAL fail')
