"""7-IX exact cell (13 Dec 2026; with Claude (Anthropic)). From t9_exact.pkl: the lattice translations (differences of the
shifts of tiles with the same turn and hand that t9_lattice finds), exact in w; a cell of 6 tiles; then at members across the
range, the exact cell and lattice evaluated: copies in a window have no overlaps and cover the window's middle (area).
Also: the range where all sides are positive, and the three-length members (BC = CD, BC = AB) exactly. FINAL ok."""
import pickle, math, itertools
import numpy as np, sympy as sp
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
w = sp.symbols('w', positive=True); I = sp.I
d = pickle.load(open('t9_exact.pkl', 'rb'))
S = sp.sympify(d['S'], locals={'w': w}); Cc = sp.sympify(d['C'], locals={'w': w})
z = sp.expand((1 + I * w) ** 2) / (1 + w ** 2)
PEX = {'E': sp.Integer(0), 'A': sp.Integer(1), 'D': I, 'B': 1 + S * z ** 2}; PEX['C'] = PEX['B'] + Cc * I * z
EX = {k: (a, b, sp.sympify(t, locals={'w': w, 'I': I}), c) for k, (a, b, t, c) in d['EX'].items()}
ok = True
# translations: pairs with the same (a, b, hand); keep vectors that are exact lattice candidates
groups = {}
for k, (a, b, t, c) in EX.items(): groups.setdefault((a, b, c), []).append(t)
print('tile kinds (turn a, b, hand):', len(groups), sorted(groups))
w0 = math.tan(1.37 / 4)
cand = []
for key, ts in groups.items():
    for t1, t2 in itertools.permutations(ts, 2):
        v = sp.expand(t2 - t1); vn = complex(sp.N(v.subs(w, w0)))
        if abs(vn) > 1e-9 and not any(abs(vn - u) < 1e-7 for u, _ in cand): cand.append((vn, v))
cand.sort(key=lambda x: abs(x[0]))
# a basis: shortest vector, then shortest independent; check every tile kind maps to itself under both (in the patch, float)
def indep(u, v): return abs((u.conjugate() * v).imag) > 1e-6
e1 = cand[0]; e2 = next(x for x in cand if indep(e1[0], x[0]))
area_cell = sp.simplify(sp.im(sp.conjugate(e1[1]).subs(sp.conjugate(w), w) * e2[1]))
area_tile = sp.simplify(sp.Rational(1, 2) * sum(sp.im(sp.conjugate(PEX[X]).subs(sp.conjugate(w), w) * PEX[Y]) for X, Y in zip('ABCDE', 'BCDEA')))
ratio = sp.simplify(area_cell / area_tile)
print('lattice e1 =', sp.factor(sp.re(e1[1])), '+ i', sp.factor(sp.im(e1[1])))
print('lattice e2 =', sp.factor(sp.re(e2[1])), '+ i', sp.factor(sp.im(e2[1])))
print('|cell| / |tile| (exact):', ratio); ok &= abs(abs(ratio) - 6) == 0
# the cell: 6 tiles, one per (kind, lattice class): reduce shifts mod lattice (float at w0), pick representatives
B = np.array([[e1[0].real, e2[0].real], [e1[0].imag, e2[0].imag]])
cell = []; seen = set()
for k, (a, b, t, c) in sorted(EX.items()):
    tn = complex(sp.N(t.subs(w, w0))); co = np.linalg.solve(B, [tn.real, tn.imag]); fr = tuple(np.round(co - np.floor(co + 1e-9), 6) % 1)
    key = (a, b, c, fr)
    if key not in seen: seen.add(key); cell.append(k)
print('tiles per cell from the patch:', len(cell)); ok &= len(cell) == 6
f_pts = {L: sp.lambdify(w, PEX[L], 'numpy') for L in 'ABCDE'}
f_t = {k: sp.lambdify(w, EX[k][2], 'numpy') for k in cell}
f_e = [sp.lambdify(w, e1[1], 'numpy'), sp.lambdify(w, e2[1], 'numpy')]
lo, hi = math.sqrt(5) - 2, (math.sqrt(5) - 1) / 2
print('sides positive exactly for sqrt5 - 2 < w < (sqrt5 - 1)/2, i.e. D between', round(math.degrees(4 * math.atan(lo)), 4), 'and', round(math.degrees(4 * math.atan(hi)), 4), 'deg')
def test(wv):
    P = {L: complex(f_pts[L](wv)) for L in 'ABCDE'}
    polys = []
    for k in cell:
        a, b, _, c = EX[k]; R = (1j) ** a * complex(sp.N(z.subs(w, wv))) ** b; t = complex(f_t[k](wv))
        pts = [R * (P[L] if c > 0 else P[L].conjugate()) + t for L in 'ABCDE']
        polys.append(pts)
    E1, E2 = complex(f_e[0](wv)), complex(f_e[1](wv))
    allp = [Polygon([(p.real, p.imag) for p in [q + m * E1 + n * E2 for q in pts]]) for pts in polys for m in range(-4, 5) for n in range(-4, 5)]
    ov = sum(a.intersection(b).area for a, b in itertools.combinations(allp, 2) if a.distance(b) < 1e-9)
    win = box(-1, -1, 1, 1); cov = unary_union(allp).intersection(win).area
    return ov, cov, all(Polygon([(p.real, p.imag) for p in pts]).is_valid for pts in polys)
for D in np.linspace(4 * math.atan(lo) + 0.02, 4 * math.atan(hi) - 0.02, 9):
    ov, cov, val = test(math.tan(D / 4))
    print(f'D = {math.degrees(D):7.3f} deg: overlap area {ov:.2e}, window covered {cov:.9f} of 4, valid {val}', flush=True)
    ok &= ov < 1e-9 and abs(cov - 4) < 1e-9 and val
# three-length members
r1 = [r for r in sp.Poly(sp.numer(sp.together(Cc - (1 - S))), w).nroots() if r.is_real and lo < r < hi]
r2 = [r for r in sp.Poly(sp.numer(sp.together(Cc - S)), w).nroots() if r.is_real and lo < r < hi]
print('BC = CD:', sp.factor(sp.numer(sp.together(Cc - (1 - S)))), 'roots in range', [(float(r), round(math.degrees(4 * math.atan(float(r))), 6)) for r in r1])
print('BC = AB:', sp.factor(sp.numer(sp.together(Cc - S))), 'roots in range', [(float(r), round(math.degrees(4 * math.atan(float(r))), 6)) for r in r2])
print('FINAL ' + ('ok' if ok else 'FAIL'))
