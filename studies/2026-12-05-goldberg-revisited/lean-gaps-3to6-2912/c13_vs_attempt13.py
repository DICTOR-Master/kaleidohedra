"""Lean gaps Parts III-VI (29 Dec 2026): the 14-faced cell of the earlier rebuild (Part V attempt13.py: layers of the full p4g
orbit, odd layers moved by (t, -t), heights k h) classified by the same face test as region R3 of the 13-I screw family.
With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as Fr
import sympy as sp
H = Fr(1, 2)
def cell(a, h2, t):
    b = H - a; p = (a, b, 0)
    base = [(a, b), (-b, a), (-a, -b), (b, -a)]
    pts = []
    for k in (-2, -1, 0, 1, 2):
        sh = (t, -t) if k % 2 else (0, 0)
        for x, y in base:
            for i in range(-2, 3):
                for j in range(-2, 3):
                    q = (x + i + sh[0], y + j + sh[1], k)
                    if q != p and (q[0] - a) ** 2 + (q[1] - b) ** 2 <= Fr(9, 4): pts.append(q)
    P = [((q[0] - a, q[1] - b, h2 * q[2]), (q[0] ** 2 + q[1] ** 2 + h2 * q[2] ** 2 - a * a - b * b) / 2, q) for q in pts]
    P.sort(key=lambda r: r[1] ** 2 / (r[0][0] ** 2 + r[0][1] ** 2 + r[0][2] ** 2 / h2))
    return P

def poly(P, ALL, h2):
    def det3(m): return (m[0][0]*(m[1][1]*m[2][2]-m[1][2]*m[2][1]) - m[0][1]*(m[1][0]*m[2][2]-m[1][2]*m[2][0]) + m[0][2]*(m[1][0]*m[2][1]-m[1][1]*m[2][0]))
    V = {}
    for tr in itertools.combinations(range(len(P)), 3):
        rows = [P[j][0] for j in tr]; d = det3(rows)
        if d == 0: continue
        sol = []
        for c in range(3):
            m = [list(r) for r in rows]
            for r in range(3): m[r][c] = P[tr[r]][1]
            sol.append(det3(m) / d)
        v = tuple(sol)
        if v in V: continue
        if all(P[j][1] - sum(x * y for x, y in zip(P[j][0], v)) >= 0 for j in range(len(P))):
            V[v] = frozenset(j for j in range(len(P)) if P[j][1] == sum(x * y for x, y in zip(P[j][0], v)))
    vs = sorted(V)
    bad = [r for r in ALL if r not in P and any(r[1] - sum(x * y for x, y in zip(r[0], v)) < 0 for v in vs)]
    if bad: return None, bad
    faces = [j for j in range(len(P)) if sum(1 for v in vs if j in V[v]) >= 3]
    return vs, V, P, faces
a, h2, t = Fr(sys.argv[1]), Fr(sys.argv[2]), Fr(sys.argv[3])
ALL = cell(a, h2, t); P = ALL[:20]
while True:
    r = poly(P, ALL, h2)
    if r[0] is None: P = P + r[1][:4]; continue
    vs, V, P, faces = r; break
h = sp.sqrt(sp.Rational(h2.numerator, h2.denominator))
print(f'attempt13 cell a = {a}, h^2 = {h2}, t = {t}: {len(vs)} corners, {len(faces)} faces')
for j in faces:
    on = [v for v in vs if j in V[v]]
    n = P[j][0]; q = P[j][2]
    # order and side lengths in true coordinates
    cx = sum(v[0] for v in on) / len(on); cy = sum(v[1] for v in on) / len(on); cz = sum(v[2] for v in on) / len(on)
    import math
    nn = (float(n[0]), float(n[1]), float(n[2]) / float(h2) * float(h))  # true normal
    u = (float(on[0][0] - cx), float(on[0][1] - cy), float(on[0][2] - cz) * float(h))
    w = (nn[1]*u[2]-nn[2]*u[1], nn[2]*u[0]-nn[0]*u[2], nn[0]*u[1]-nn[1]*u[0])
    ang = lambda v: math.atan2(sum(a_*b_ for a_, b_ in zip(w, (float(v[0]-cx), float(v[1]-cy), float(v[2]-cz)*float(h)))), sum(a_*b_ for a_, b_ in zip(u, (float(v[0]-cx), float(v[1]-cy), float(v[2]-cz)*float(h)))))
    on.sort(key=ang)
    sides = [(on[k][0]-on[k-1][0])**2 + (on[k][1]-on[k-1][1])**2 + h2*(on[k][2]-on[k-1][2])**2 for k in range(len(on))]
    kind = ''
    if len(on) == 4:
        s = sides
        kind = 'rhomb' if len(set(s)) == 1 else 'kite' if (s[0] == s[1] and s[2] == s[3]) or (s[1] == s[2] and s[3] == s[0]) else 'opposite sides equal' if (s[0] == s[2] and s[1] == s[3]) else 'other'
    orient = 'vertical' if n[2] == 0 else 'horizontal' if n[0] == 0 and n[1] == 0 else f'inclined, slope^2 {(n[0]**2 + n[1]**2) / (n[2]**2 / h2)}'
    print(f'   {len(on)}-gon from point {q}: {orient} {kind}')
