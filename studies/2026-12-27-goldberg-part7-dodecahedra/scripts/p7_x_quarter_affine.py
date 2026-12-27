"""Part VII (27 Dec 2026): is the quarter of 12-X-0 (cut by the mid-plane and the vertical mirror plane through E2, P, O31; P on
the median, barycentric (a, 1 - 2a, a), 0 < a < 1/2) affinely a 7-XXIX (Part III pin_piece(3, f, H))? Same combinatorial type
(p7_x_quarters.py: 4,4,4,3,3,3,3; 12 edges; 3, 4). All 5040 vertex bijections; affine map from four independent pairs; the other
three pairs solved exactly for a, f, H. Answer: the members (a, f) for which it is, or none. With Claude (Anthropic)."""
import itertools, sympy as sp
a, f, H, L = sp.symbols('a f H L')
L = 1
Q = [(0, 0, L), (1, 0, L), (1 - 2*a, a, 2*L), (1 - a, -a, 0), (2*a - 1, 1 - a, 0), (0, 0, 0), (1, 0, 0)]
names = ['E1 top', 'E2 top', 'P', 'O12', 'O31', 'E1 base', 'E2 base']
cs = [(1, 0), (-1, 1), (0, -1)]; c0, c1, cm = cs
q1 = tuple(c0[k] + f*(c1[k] - c0[k]) for k in range(2)); X = tuple(cm[k] + f*(c0[k] - cm[k]) for k in range(2)); q2 = tuple(c0[k] + f*(cm[k] - c0[k]) for k in range(2))
V = [(c0[0], c0[1], -H), (*q1, -H), (*X, -H), (0, 0, -H), (0, 0, 0), (c0[0], c0[1], 0), (*q2, H)]
M = sp.Matrix; found = set()
for perm in itertools.permutations(range(7)):
    A = [Q[i] for i in perm]
    X4 = M([[*A[k], 1] for k in range(4)]); dt = sp.simplify(X4.det())
    if dt == 0: continue
    T = X4.adjugate() * M([list(V[k]) for k in range(4)])     # T / det
    eqs = []
    for k in range(4, 7):
        row = M([[*A[k], 1]]) * T
        eqs += [sp.expand(sp.numer(sp.together(row[0, j] - dt * V[k][j]))) for j in range(3)]
    eqs = [e for e in eqs if e != 0]
    try: sols = sp.solve(eqs, [a, f, H], dict=True)
    except Exception: continue
    for so in sols:
        if len(so) < 3 and any(v not in so for v in (a, f)): 
            free = [v for v in (a, f, H) if v not in so]; found.add(('family', str(so), str(free), tuple(perm))); continue
        av, fv, Hv = so.get(a), so.get(f), so.get(H)
        if all(x is not None and x.is_real for x in (av, fv)) and 0 < av < sp.Rational(1, 2) and 0 < fv < 1 and (Hv is None or Hv != 0) and dt.subs(so) != 0:
            found.add((str(av), str(fv), str(Hv)))
print('affine maps from the 12-X-0 quarter onto a 7-XXIX:', sorted(found) if found else 'none, for every a in (0, 1/2) and every f')
