# Step 1c, exact (sympy, no floats): the three pieces round apex N; corners, faces (by exact supporting planes), convexity
# (volume of the hull = sum of the pieces' volumes), face shapes, edges, dihedral angles (exact cosines).
import sys, itertools, sympy as sp
exec(open(sys.argv[2]).read().split('CAN = piece')[0])
PIECES = [piece(O, [A[i], A[(i + 1) % 3], N]) for i in range(3)]
def key(p): return tuple(sp.nsimplify(sp.simplify(c)) for c in p)
pts = {}
for P in PIECES:
    for p in P: pts.setdefault(key(p), sp.Matrix(key(p)))
V = list(pts.values()); print('distinct corners of the union', len(V))
def planes(V):
    out = {}
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = (V[b] - V[a]).cross(V[c] - V[a]); n = sp.simplify(n)
        if n == sp.zeros(3, 1): continue
        s = [sp.simplify(n.dot(v - V[a])) for v in V]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            on = frozenset(i for i, x in enumerate(s) if x == 0)
            if len(on) >= 3: out[on] = n if all(x <= 0 for x in s) else -n
    return out
def extreme(V):                                 # a corner of the hull lies on three or more of its face planes
    F = planes(V); keep = [i for i in range(len(V)) if sum(1 for f in F if i in f) >= 3]
    W = [V[i] for i in keep]; return W, planes(W)
V, H = extreme(V)
print('corners of the hull', len(V))
print('faces of the hull', len(H), 'sizes', sorted(len(f) for f in H))
def vol(P):                                     # exact volume of a convex point set: cone from its first point over faces
    W, F = extreme(list({key(p): sp.Matrix(key(p)) for p in P}.values())); c = sum(W, sp.zeros(3, 1)) / len(W); tot = 0
    for f, n in F.items():
        idx = list(f); q = [W[i] for i in idx]; m = sum(q, sp.zeros(3, 1)) / len(q); nn = n / n.norm()
        ang = sorted(idx, key=lambda i: float(sp.atan2((W[i] - m).dot(nn.cross(q[0] - m)), (W[i] - m).dot(q[0] - m))))
        for j in range(1, len(ang) - 1):
            tot += abs(sp.Matrix.hstack(W[ang[0]] - c, W[ang[j]] - c, W[ang[j + 1]] - c).det()) / 6
    return sp.nsimplify(sp.simplify(tot))
vp = [vol(P) for P in PIECES]; vh = vol(V)
print('piece volumes', vp, 'sum', sp.simplify(sum(vp)), 'hull volume', vh, 'CONVEX UNION' if sp.simplify(sum(vp) - vh) == 0 else 'NOT CONVEX')
E = set()
for f in H:
    for a, b in itertools.combinations(f, 2):
        if sum(1 for g in H if a in g and b in g) == 2: E.add(frozenset((a, b)))
print('edges', len(E), 'Euler V-E+F =', len(V) - len(E) + len(H))
cos = set()
for f, g in itertools.combinations(H, 2):
    if len(f & g) == 2:
        c = sp.nsimplify(sp.simplify(-H[f].dot(H[g]) / (H[f].norm() * H[g].norm()))); cos.add(c)
print('dihedral angle cosines (exact)', sorted(cos, key=float), [round(float(sp.deg(sp.acos(c))), 3) for c in sorted(cos, key=float)])
