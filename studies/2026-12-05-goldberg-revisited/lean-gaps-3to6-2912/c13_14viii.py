"""Lean gaps Parts III-VI (29 Dec 2026): region R3 (8060-(24)) of the 13-I family against Goldberg's text for 14-VIII
(1979 p. 495): 'developed around a prism of a symmetric plane-filling pentagon of Type 4. Equally inclined planes are passed
through four of the five edges of each of the pentagonal faces of the prism. The produced pyramids are truncated. Rhombic
parts of four of the lateral faces of the prism are retained. The remaining faces consist of two quadrilateral kites and
eight hexagons.'  Exact arithmetic (sympy), true coordinates. With Claude (Anthropic)."""
import sys, itertools
import sympy as sp
sys.path.insert(0, '.')
from gen_reg13 import poly_at, NEAR, xyz, plane
H = sp.Rational(1, 2)

def faces_true(a, D):
    vs, inc, fac = poly_at(a, D)
    h = sp.sqrt(D)
    V = [sp.Matrix([v[0], v[1], h * v[2]]) for v in vs]
    out = []
    for j in fac:
        X, Y, Z = xyz(j, a)
        n = sp.Matrix([X - a, Y - (H - a), h * Z])
        idx = [i for i in range(len(vs)) if j in inc[i]]
        c = sum((V[i] for i in idx), sp.zeros(3, 1)) / len(idx)
        # order around the normal
        u = (V[idx[0]] - c); u = u / sp.sqrt(u.dot(u)); w = n.cross(u); w = w / sp.sqrt(w.dot(w))
        ang = lambda i: sp.atan2(float((V[i] - c).dot(w)), float((V[i] - c).dot(u)))
        idx.sort(key=ang)
        sides = [sp.nsimplify(sp.simplify((V[idx[k]] - V[idx[(k + 1) % len(idx)]]).dot(V[idx[k]] - V[idx[(k + 1) % len(idx)]]))) for k in range(len(idx))]
        out.append(dict(j=j, near=NEAR[j], n=n, idx=idx, sides=sides, P=[V[i] for i in idx]))
    return V, out

def kind4(s):
    s = [sp.simplify(x) for x in s]
    if all(sp.simplify(x - s[0]) == 0 for x in s): return 'rhomb'
    if (sp.simplify(s[0] - s[1]) == 0 and sp.simplify(s[2] - s[3]) == 0) or (sp.simplify(s[1] - s[2]) == 0 and sp.simplify(s[3] - s[0]) == 0): return 'kite'
    if sp.simplify(s[0] - s[2]) == 0 and sp.simplify(s[1] - s[3]) == 0: return 'parallelogram-like (opposite sides equal)'
    return 'other'

def pentagon(a):
    """the plane Dirichlet cell of the projected orbit (p4g): type-4 pentagon"""
    pts = []
    for k in range(4):
        cx = [a, a - H, -a, H - a][k]; cy = [H - a, a, a - H, -a][k]
        for l in range(-2, 3):
            for m in range(-2, 3):
                q = (l + cx, m + cy)
                if q != (a, H - a): pts.append((k, l, m, q))
    p = (a, H - a); L = []
    for k, l, m, q in pts:
        nx, ny = q[0] - p[0], q[1] - p[1]; L.append(((nx, ny), (q[0]**2 + q[1]**2 - p[0]**2 - p[1]**2) / 2, (k, l, m)))
    V = {}
    for (n1, d1, i1), (n2, d2, i2) in itertools.combinations(L, 2):
        det = n1[0] * n2[1] - n1[1] * n2[0]
        if det == 0: continue
        x = (d1 * n2[1] - d2 * n1[1]) / det; y = (n1[0] * d2 - n2[0] * d1) / det
        if all(n[0] * x + n[1] * y <= d for n, d, _ in L):
            V.setdefault((x, y), set()).update([i1, i2])
    edges = [i for n, d, i in L if sum(1 for v in V if n[0] * v[0] + n[1] * v[1] == d) >= 2]
    return V, edges

for a, D in [(sp.Rational(5, 24), sp.Rational(1, 10)), (sp.Rational(1, 4), sp.Rational(1, 20)), (sp.Rational(1, 8), sp.Rational(3, 10)), (sp.Rational(1, 5), sp.Rational(1, 5))]:
    t = abs(H - 2 * a); assert t < D < sp.Rational(1, 4) + t**2
    V, F = faces_true(a, D)
    print(f'a = {a}, D = h^2 = {D}: {len(V)} corners, {len(F)} faces')
    for f in F:
        vert = f['n'][2] == 0; hor = f['n'][0] == 0 and f['n'][1] == 0
        k = len(f['idx'])
        incl = '' if vert or hor else f" slope^2 (horizontal part / vertical part of normal) = {sp.nsimplify((f['n'][0]**2 + f['n'][1]**2) / f['n'][2]**2)}"
        print(f"   {k}-gon near {f['near']} {'vertical' if vert else 'horizontal' if hor else 'inclined'}"
              f"{(' ' + kind4(f['sides'])) if k == 4 else ''}{incl}")
    PV, PE = pentagon(a)
    print('   plane cell of the projected orbit:', len(PV), 'corners; edges from', PE)
    # are the vertical faces on pentagon edges?
    print('   vertical faces of the solid from', [f['near'][:3] for f in F if f['n'][2] == 0])
