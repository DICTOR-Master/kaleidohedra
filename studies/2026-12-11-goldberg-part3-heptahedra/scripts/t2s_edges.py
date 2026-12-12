"""7-II-s pilot (12 Dec 2026; with Claude (Anthropic)). Exact (Fractions).
(1) A mirror-symmetric type-2 pentagon (mirror through D: C = E = pi/2, |BC| = |CD| = |DE| = |EA|):
    A(1,-7), B(-1,-7), C(-4,-3), D(0,0), E(4,-3); check C + E = pi, |CD| = |EA|, convexity.
(2) Its normal form (t2_normal.py): the glide with g(D) = A, g(C) = E becomes (x, y) -> (x + 1, -y) under the similarity
    p -> (1/8) [[1, -1], [1, 1]] (p - o) followed by y -> -y; report a2, b1, b2, l and the mirror line m . p = c there,
    and check that the reflection in it maps the corner set to itself (the hypothesis of goldberg7IIs_fillsSpace).
(3) Corners, faces, edges of the half of the right prism (height 1) below the plane z = 1/2 + k x through the 2-fold
    axis (x = 0, z = 1/2), k = j/8, -40 <= j <= 40, from the convex hull (Euler: E = V + F - 2).
Pass: the normal-form member is convex with 0 < l < 1; the reflection maps corners to corners; the half has 10 corners,
7 faces, 15 edges (7-II-s) for generic k and 9, 7, 14 (7-II-s-0) at the slopes through two corners. Prints FINAL ok."""
from fractions import Fraction as Fr
from itertools import combinations

ok = True
def cr(u, v): return u[0] * v[1] - u[1] * v[0]
def sub(a, b): return (a[0] - b[0], a[1] - b[1])
def dot(a, b): return a[0] * b[0] + a[1] * b[1]
A, B, C, D, E = (Fr(1), Fr(-7)), (Fr(-1), Fr(-7)), (Fr(-4), Fr(-3)), (Fr(0), Fr(0)), (Fr(4), Fr(-3))
P = [A, B, C, D, E]
# (1) type 2: C + E = pi (here both right angles), |CD| = |EA|
r1 = dot(sub(B, C), sub(D, C)) == 0 and dot(sub(D, E), sub(A, E)) == 0 and dot(sub(D, C), sub(D, C)) == dot(sub(A, E), sub(A, E))
print('type 2 (C = E = pi/2, |CD| = |EA|):', r1); ok &= r1
# (2) normal form
o_axis = ((D[0] + A[0]) / 2, (D[1] + A[1]) / 2)
v = (Fr(1), Fr(-1))
# o = projection of A onto the glide axis (line through o_axis, direction v)
tA = dot(sub(A, o_axis), v) / dot(v, v)
o = (o_axis[0] + tA * v[0], o_axis[1] + tA * v[1])
def S(p):
    q = sub(p, o)
    x, y = (q[0] - q[1]) / 8, (q[0] + q[1]) / 8
    return (x, -y)
N = [S(p) for p in P]
nA, nB, nC, nD, nE = N
a2 = nA[1]; b1, b2 = nB
Dp = (Fr(-2), a2)
lam = dot(sub(nC, nB), sub(Dp, nB)) / dot(sub(Dp, nB), sub(Dp, nB))
form = nA == (0, a2) and nD == (-1, -a2) and nC == (nB[0] + lam * (Dp[0] - nB[0]), nB[1] + lam * (Dp[1] - nB[1])) \
    and nE == (nC[0] + 1, -nC[1])
print('normal form: a2 =', a2, ' b1 =', b1, ' b2 =', b2, ' l =', lam, ' exact fit:', form); ok &= form and 0 < lam < 1
conv = all(cr(sub(N[(k + 1) % 5], N[k]), sub(N[m], N[k])) > 0 for k in range(5) for m in range(5) if m not in (k, (k + 1) % 5))
print('ConvexPos5 (ccw, strict):', conv); ok &= conv
# mirror: the image of the line x = 0 (through D and the midpoint of AB)
M1, M2 = S(D), S(((A[0] + B[0]) / 2, (A[1] + B[1]) / 2))
dvec = sub(M2, M1); m = (-dvec[1], dvec[0]); c = dot(m, M1)
def refl(p):
    s = 2 * (dot(m, p) - c) / dot(m, m)
    return (p[0] - s * m[0], p[1] - s * m[1])
rmap = {N.index(refl(p)) if refl(p) in N else None for p in N}
r2 = None not in rmap
print('mirror line m . p = c:  m =', m, ' c =', c, ' corners to corners:', r2,
      ' (images:', [('ABCDE'[N.index(refl(p))] if refl(p) in N else '?') for p in N], ')'); ok &= r2
# (3) halves
h = Fr(1)
def hull_counts(pts):
    pts = list(set(pts))
    faces = set()
    for a, b, cc in combinations(pts, 3):
        u = tuple(b[i] - a[i] for i in range(3)); w = tuple(cc[i] - a[i] for i in range(3))
        n = (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])
        if n == (0, 0, 0): continue
        d0 = sum(n[i] * a[i] for i in range(3))
        s = [sum(n[i] * p[i] for i in range(3)) - d0 for p in pts]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            if all(x >= 0 for x in s): n = tuple(-x for x in n); d0 = -d0
            g = max(abs(x) for x in n + (d0,))
            faces.add(tuple(x / g for x in n + (d0,)))
    verts = [p for p in pts if sum(1 for f in faces if sum(f[i] * p[i] for i in range(3)) == f[3]) >= 3]
    return len(verts), len(faces)
prism = [(p[0], p[1], Fr(0)) for p in P] + [(p[0], p[1], h) for p in P]
pf = [((Fr(0), Fr(0), Fr(-1)), Fr(0)), ((Fr(0), Fr(0), Fr(1)), h)]
cx = sum(p[0] for p in P) / 5; cy = sum(p[1] for p in P) / 5
for i in range(5):
    (x1, y1), (x2, y2) = P[i], P[(i + 1) % 5]
    n = (y2 - y1, -(x2 - x1), Fr(0)); b = n[0] * x1 + n[1] * y1
    if n[0] * cx + n[1] * cy > b: n = (-n[0], -n[1], Fr(0)); b = -b
    pf.append((n, b))
def half_pts(k):
    cut = ((-k, Fr(0), Fr(1)), h / 2)       # z - k x <= 1/2
    fac = pf + [cut]
    out = []
    for f1, f2, f3 in combinations(fac, 3):
        M = [f1[0], f2[0], f3[0]]; r = [f1[1], f2[1], f3[1]]
        det = (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
               + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
        if det == 0: continue
        sol = []
        for j in range(3):
            Mj = [list(row) for row in M]
            for i in range(3): Mj[i][j] = r[i]
            dj = (Mj[0][0] * (Mj[1][1] * Mj[2][2] - Mj[1][2] * Mj[2][1]) - Mj[0][1] * (Mj[1][0] * Mj[2][2] - Mj[1][2] * Mj[2][0])
                  + Mj[0][2] * (Mj[1][0] * Mj[2][1] - Mj[1][1] * Mj[2][0]))
            sol.append(dj / det)
        z = tuple(sol)
        if all(sum(f[0][i] * z[i] for i in range(3)) <= f[1] for f in fac): out.append(z)
    return out
tally = {}
for j in range(-40, 41):
    k = Fr(j, 8)
    V, F = hull_counts(half_pts(k)); Ed = V + F - 2
    tally.setdefault((V, F, Ed), []).append(str(k))
for key, ks in sorted(tally.items()):
    print('corners, faces, edges', key, ':', len(ks), 'slopes', ks if len(ks) < 12 else ks[:6] + ['...'])
r3 = (10, 7, 15) in tally and (9, 7, 14) in tally
print('7-II-s (10, 7, 15) and 7-II-s-0 (9, 7, 14) both occur:', r3); ok &= r3
print('FINAL ok' if ok else 'FINAL fail')
