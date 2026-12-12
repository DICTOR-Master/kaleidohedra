"""7-IX-s pilot (13 Dec 2026; with Claude (Anthropic)). Exact (Fractions).
The only mirror-symmetric James (type-9) pentagon: E = A = D = pi/2, B = C = 3 pi/4, EA = DE = 1, AB = CD = 1/2 (a unit
square with one corner cut off). Scaled by sqrt 2 and placed with its mirror as the y axis it is the splayed symmetric
type-1 pentagon of Hepta7Is.lean with a = 1/2, p = 1, q = 1/2, r = 3/2: B1 = (-1/2, 0) (James C), B2 = (1/2, 0) (B),
C2 = (1, 1/2) (A), A = (0, 3/2) (E), C1 = (-1, 1/2) (D). Checks: the splayed condition (p - a) r = q (2p - a); James's
conditions (right angles at E, A, D; EA = DE; AB = CD; EA = AB + CD, squared: EA^2 = 4 AB^2). Then the halves of the
right prism (height 1) below z - 1/2 = m x for m = j/8, -40 <= j <= 40: corners, faces, edges.
Pass: 10/7/15 (7-IX-s, F23) at general slopes and 9/7/14 (7-IX-s-0, F24) at the slopes through two corners. FINAL ok."""
from fractions import Fraction as Fr
from itertools import combinations
def dot(u, v): return u[0] * v[0] + u[1] * v[1]
def sub(u, v): return (u[0] - v[0], u[1] - v[1])
ok = True
a, p, q, r = Fr(1, 2), Fr(1), Fr(1, 2), Fr(3, 2)
B1, B2, C2, A_, C1 = (-a, Fr(0)), (a, Fr(0)), (p, q), (Fr(0), r), (-p, q)
P = [B1, B2, C2, A_, C1]
c1 = (p - a) * r == q * (2 * p - a)
JE, JA, JD, JB, JC = A_, C2, C1, B2, B1
c2 = dot(sub(JA, JE), sub(JD, JE)) == 0 and dot(sub(JE, JA), sub(JB, JA)) == 0 and dot(sub(JC, JD), sub(JE, JD)) == 0
EA2 = dot(sub(JA, JE), sub(JA, JE)); DE2 = dot(sub(JE, JD), sub(JE, JD)); AB2 = dot(sub(JB, JA), sub(JB, JA)); CD2 = dot(sub(JD, JC), sub(JD, JC))
c3 = EA2 == DE2 and AB2 == CD2 and EA2 == 4 * AB2
print('splayed condition:', c1, ' right angles at E, A, D:', c2, ' EA = DE, AB = CD, EA = AB + CD:', c3); ok &= c1 and c2 and c3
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
print('7-IX-s (10, 7, 15) and 7-IX-s-0 (9, 7, 14) both occur:', r3); ok &= r3
print('FINAL ok' if ok else 'FINAL fail')
