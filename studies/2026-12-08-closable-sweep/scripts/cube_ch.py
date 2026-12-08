"""Cube x CH (Concordance grid, cube row, c/h-stackings column "86 (?)"): the sourced sentence and an exact re-check.
Source: #86 The HexOct Family, Section 5 and Theorem (iii): at weight lambda = 3/8 of the Rule of Halves walk the octahedral
pieces vanish and the tetrahedral pieces of the cubic stacking are cubes of edge 1/sqrt2 (ball diameter 1); with #57 (The Rule
of Halves, Main theorem: each tetrahedral hole's piece is the piece of the pure stacking of its nearest layer's type) every
tetrahedral hole nearest a c layer of ANY close-packed stacking holds such a cube; #86: every c layer is a layer of two-cube bricks.
Exact re-check here (rationals; cubic frame of the fcc lattice with cube edge a = 1, so ball diameter 1/sqrt2 and weights
lambda/2): the power cell of a tetrahedral site at lambda = 3/8 is a cube of edge 1/2 (= 1/sqrt2 at ball diameter 1) and the
octahedral cell has volume 0. Control that must fail the cube test: lambda = 1/3 (a truncated cube, #57/#86 table)."""
import itertools, sys
from fractions import Fraction as Fr
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)

fcc = [(i, j, k) for i in range(-2, 3) for j in range(-2, 3) for k in range(-2, 3)]
fcc = [tuple(Fr(c, 2) for c in p) for p in fcc if sum(p) % 2 == 0]
q, h = Fr(1, 4), Fr(1, 2)
def sites(lam):
    w = lam / 2
    S = []
    for p in fcc:
        S.append((tuple(a + b for a, b in zip(p, (q, q, q))), w)); S.append((tuple(a + b for a, b in zip(p, (3 * q, 3 * q, 3 * q))), w))
        S.append((tuple(a + b for a, b in zip(p, (h, 0, 0))), Fr(0)))
    return S

def solve3(A, b):
    import sympy as sp
    M = sp.Matrix(A)
    if M.det() == 0: return None
    x = M.LUsolve(sp.Matrix(b)); return tuple(Fr(str(v)) for v in x)

def cell(center, wc, S, R2=Fr(3, 2)):
    H = []
    for p, w in S:
        if p == center: continue
        dd = sum((a - b) ** 2 for a, b in zip(p, center))
        if dd > R2: continue
        n = tuple(2 * (a - b) for a, b in zip(p, center))
        c = sum(a * a for a in p) - sum(a * a for a in center) - w + wc
        H.append((n, c))
    V = set()
    for (n1, c1), (n2, c2), (n3, c3) in itertools.combinations(H, 3):
        x = solve3([n1, n2, n3], [c1, c2, c3])
        if x is None: continue
        if all(sum(a * b for a, b in zip(n, x)) <= c for n, c in H): V.add(x)
    return sorted(V)

for lam, must in ((Fr(3, 8), True), (Fr(1, 3), False)):
    S = sites(lam)
    t0 = (q, q, q); V = cell(t0, lam / 2, S)
    xs = sorted(set(v[0] for v in V)); ys = sorted(set(v[1] for v in V)); zs = sorted(set(v[2] for v in V))
    is_cube = (len(V) == 8 and len(xs) == len(ys) == len(zs) == 2 and xs[1] - xs[0] == ys[1] - ys[0] == zs[1] - zs[0])
    edge = xs[1] - xs[0] if is_cube else None
    lab = f'lambda = {lam}: tetrahedral power cell has {len(V)} corners' + (f', a cube of edge {edge} (cube frame a = 1), i.e. 1/sqrt2 at ball diameter 1' if is_cube else ' (not a cube)')
    chk(lab if must else 'control must fail: ' + lab, (is_cube and edge == Fr(1, 2)) if must else not is_cube)
    o0 = (h, Fr(0), Fr(0)); Vo = cell(o0, Fr(0), S)
    if must: chk(f'lambda = 3/8: the octahedral cell is a single point {Vo} (volume 0: the octahedral pieces vanish)', len(Vo) == 1)
    else: chk(f'control: lambda = 1/3: the octahedral cell is a solid ({len(Vo)} corners)', len(Vo) >= 4)
print('SENTENCE: Cubes sit on every close-packed stacking: at the end of the Rule of Halves walk, lambda = 3/8, every tetrahedral hole '
      'nearest a c layer holds a cube of edge 1/sqrt2 and every c layer is a layer of two-cube bricks (#86 Section 5, with #57).')
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
