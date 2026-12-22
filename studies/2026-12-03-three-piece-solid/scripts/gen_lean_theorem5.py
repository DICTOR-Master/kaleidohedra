# Generator of ThreeGen.lean (Theorem 5 of paper #127): cover of the fundamental parallelepiped, triangulation of the
# solid, extreme corners. Exact rationals only.
import itertools, sys, math
from fractions import Fraction as F
from functools import reduce

SI = [((-1,-1,-1),9),((1,1,1),15),((-1,1,1),9),((1,-1,1),9),((1,1,-1),9),
      ((1,-1,0),12),((-1,1,0),12),((0,1,-1),12),((0,-1,1),12),((1,0,-1),12),((-1,0,1),12)]
CORNERS = [(-9,-3,3),(-9,3,-3),(-7,-7,5),(-7,5,-7),(-3,-9,3),(-3,-3,9),(-3,3,-9),(-3,9,-3),(3,-9,-3),(3,-3,-9),
           (3,3,9),(3,9,3),(5,-7,-7),(9,-3,-3),(9,3,3)]
def lin_inv(k):
    if k == 0: return ((-1,0,0),(0,-1,0),(0,0,1)), (9,3,3)
    return ((0,-1,0),(-1,0,0),(0,0,-1)), (-3,-9,3)
def latvec(a,b,c): return (24*a+12*b+12*c, 12*b, 12*c)
def tile_ineqs(k, abc):
    M, d = lin_inv(k); t = latvec(*abc); out = []
    for n, b in SI:
        m = tuple(sum(n[i]*M[i][j] for i in range(3)) for j in range(3))
        out.append((m, b - sum(n[i]*d[i] for i in range(3)) + sum(m[j]*t[j] for j in range(3))))
    return out
def det3(a, b, c):
    return (a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0]))
def solve3(tr):
    M = [list(map(F, h[0])) for h in tr]; r = [F(h[1]) for h in tr]
    d = det3(*M)
    if d == 0: return None
    out = []
    for col in range(3):
        N = [row[:] for row in M]
        for i in range(3): N[i][col] = r[i]
        out.append(det3(*N) / d)
    return tuple(out)
def dot(n, p): return sum(F(n[i])*p[i] for i in range(3))
def verts(H):
    H = list({(tuple(n), F(b)) for n, b in H}); V = set()
    for tr in itertools.combinations(H, 3):
        p = solve3(tr)
        if p is not None and all(dot(n, p) <= b for n, b in H): V.add(p)
    return list(V)
def fulldim(V):
    if len(V) < 4: return False
    p0 = V[0]; vs = [tuple(v[i]-p0[i] for i in range(3)) for v in V[1:]]
    return any(det3(a, b, c) != 0 for a, b, c in itertools.combinations(vs, 3))
def bsp(R, C):
    V = verts(R)
    for c in C:
        if all(dot(n, v) <= b for n, b in c[-1] for v in V): return ('leaf', c)
    best = None
    planes = sorted({(n, b) for c in C for n, b in c[-1]})
    for n, b in planes:
        vals = [dot(n, v) - b for v in V]
        if not (min(vals) < 0 < max(vals)): continue
        nn = tuple(-x for x in n)
        Cl = [c for c in C if fulldim(verts(R + [(n, b)] + c[-1]))]
        Cr = [c for c in C if fulldim(verts(R + [(nn, -b)] + c[-1]))]
        sc = (max(len(Cl), len(Cr)), len(Cl) + len(Cr))
        if best is None or sc < best[0]: best = (sc, n, b, Cl, Cr)
    _, n, b, Cl, Cr = best
    nn = tuple(-x for x in n)
    return ('split', n, b, bsp(R + [(n, b)], Cl), bsp(R + [(nn, -b)], Cr))
def form(n, var=('x', 'y', 'z')):
    terms = []
    for c, v in zip(n, var):
        if c == 0: continue
        terms.append((c, v))
    s = ''
    for i, (c, v) in enumerate(terms):
        if i == 0: s += (('-' if c < 0 else '') + ('' if abs(c) == 1 else f'{abs(c)} * ') + v)
        else: s += (' - ' if c < 0 else ' + ') + ('' if abs(c) == 1 else f'{abs(c)} * ') + v
    return s
def num(q):
    q = F(q)
    if q.denominator == 1: return f'({q.numerator} : ℝ)'
    return f'(({q.numerator} : ℝ) / {q.denominator})'
cnt = [0]
def emit(t, ind, leaf):
    pad = ' ' * ind
    if t[0] == 'leaf': return pad + leaf(t[1]) + '\n'
    cnt[0] += 1; h = f'g{cnt[0]}'
    _, n, b, l, r = t
    s = pad + f'rcases le_or_gt ({form(n)}) {num(b)} with {h} | {h}\n'
    s += pad + '· ' + emit(l, ind + 2, leaf).lstrip()
    s += pad + '· ' + emit(r, ind + 2, leaf).lstrip()
    return s
out = []
# ---- 1. cover of the parallelepiped
D = [((0,-1,0),0),((0,1,0),12),((0,0,-1),0),((0,0,1),12),((-1,1,1),0),((1,-1,-1),24)]
cands = []
for k in (0, 1):
    for abc in itertools.product(range(-3, 4), repeat=3):
        T = tile_ineqs(k, abc)
        if fulldim(verts(D + T)): cands.append((k, abc, T))
tree = bsp(D, cands)
def leaf_cover(c):
    k, (a, b, cc), _ = c
    kk = 'false' if k == 0 else 'true'
    return (f'exact ⟨{kk}, {a}, {b}, {cc}, by simp only [minv, toP, latZ, solidH, Set.mem_ofPred_eq, Prod.mk_sub_mk]; '
            'push_cast; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith⟩')
out.append('''/-- **The fundamental parallelepiped is covered** by the copies (decision tree over the faces of the copies). -/
theorem cover_D (x y z : ℝ) (h1 : 0 ≤ y) (h2 : y ≤ 12) (h3 : 0 ≤ z) (h4 : z ≤ 12) (h5 : 0 ≤ x - y - z)
    (h6 : x - y - z ≤ 24) : ∃ k : Bool, ∃ a b c : ℤ, minv k ((x, y, z) - toP (latZ a b c)) ∈ solidH := by
''' + emit(tree, 2, leaf_cover))
def count(t): return 1 if t[0] == 'leaf' else count(t[3]) + count(t[4])
print('cover leaves', count(tree), file=sys.stderr)
# ---- 2. triangulation of the solid: cone from corner 0 over the faces not containing it
Fq = [tuple(F(c) for c in v) for v in CORNERS]
faces = []
for n, b in SI:
    on = [i for i, v in enumerate(Fq) if dot(n, v) == b]
    faces.append(on)
print('face sizes', [len(f) for f in faces], file=sys.stderr)
def order_face(n, on):
    P = [CORNERS[i] for i in on]; c = [sum(p[j] for p in P) / len(P) for j in range(3)]
    nf = [float(x) for x in n]
    u = [P[0][j] - c[j] for j in range(3)]
    w = [nf[1]*u[2]-nf[2]*u[1], nf[2]*u[0]-nf[0]*u[2], nf[0]*u[1]-nf[1]*u[0]]
    def ang(i):
        p = CORNERS[i]; d = [p[j] - c[j] for j in range(3)]
        return math.atan2(sum(d[j]*w[j] for j in range(3)), sum(d[j]*u[j] for j in range(3)))
    return sorted(on, key=ang)
apex = 0
tets = []
for (n, b), on in zip(SI, faces):
    if apex in on: continue
    o = order_face(n, on)
    for i in range(1, len(o) - 1): tets.append((apex, o[0], o[i], o[i+1]))
def tet_H(t):
    P = [Fq[i] for i in t]; H = []
    for skip in range(4):
        tri = [P[i] for i in range(4) if i != skip]; other = P[skip]
        u = [tri[1][j]-tri[0][j] for j in range(3)]; v = [tri[2][j]-tri[0][j] for j in range(3)]
        n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        b = dot(n, tri[0])
        if dot(n, other) > b: n = tuple(-x for x in n); b = -b
        den = reduce(math.lcm, [x.denominator for x in n] + [b.denominator])
        n = tuple(int(x * den) for x in n); b = b * den
        g = reduce(math.gcd, [abs(x) for x in n] + [abs(b.numerator)])
        H.append((tuple(x // g for x in n), b / g))
    return H
vol = sum(abs(det3(*[[Fq[t[i]][j] - Fq[t[0]][j] for j in range(3)] for i in (1, 2, 3)])) for t in tets) / 6
print('tets', len(tets), 'volume', vol, file=sys.stderr)
assert vol == 1728
C2 = [(t, tet_H(t)) for t in tets]
S_H = [(n, F(b)) for n, b in SI]
tree2 = bsp(S_H, C2)
print('hull leaves', count(tree2), file=sys.stderr)
def bary(t):
    # weights as affine forms (coefficients of x, y, z, constant) solving p = sum w_i v_i, sum w_i = 1
    P = [Fq[i] for i in t]
    # matrix columns (v_i, 1); solve for each unit vector
    M = [[P[i][r] for i in range(4)] for r in range(3)] + [[F(1)]*4]
    # invert 4x4
    A = [row[:] + [F(int(i == j)) for j in range(4)] for i, row in enumerate(M)]
    for c in range(4):
        piv = next(r for r in range(c, 4) if A[r][c] != 0); A[c], A[piv] = A[piv], A[c]
        pv = A[c][c]; A[c] = [x / pv for x in A[c]]
        for r in range(4):
            if r != c and A[r][c] != 0:
                f = A[r][c]; A[r] = [A[r][j] - f * A[c][j] for j in range(8)]
    inv = [row[4:] for row in A]
    return [(inv[i][0], inv[i][1], inv[i][2], inv[i][3]) for i in range(4)]
def affine(w):
    den = reduce(math.lcm, [x.denominator for x in w])
    a, b, c, d = [int(x * den) for x in w]
    s = []
    for coef, v in ((a, 'x'), (b, 'y'), (c, 'z')):
        if coef: s.append(f'{coef} * {v}')
    if d or not s: s.append(str(d))
    return f'(({" + ".join(s)}) / {den})'
def leaf_hull(c):
    t, _ = c; w = bary(t)
    ws = ' '.join(affine(x) for x in w)
    mems = ' '.join(f'(Set.mem_range_self {i})' for i in t)
    return (f'exact hull_of4 _ {mems} {ws} (by linarith) (by linarith) (by linarith) (by linarith) (by ring) '
            f'(by ext <;> simp [solidCorner] <;> ring)')
out.append('''/-- **The solid is the convex hull of its corners** (a triangulation from corner 0; decision tree over the faces
of its tetrahedra). -/
theorem solidH_sub_hull (x y z : ℝ) (h1 : -9 ≤ x + y + z) (h2 : x + y + z ≤ 15) (h3 : -x + y + z ≤ 9)
    (h4 : x - y + z ≤ 9) (h5 : x + y - z ≤ 9) (h6 : x - y ≤ 12) (h7 : y - x ≤ 12) (h8 : y - z ≤ 12) (h9 : z - y ≤ 12)
    (h10 : x - z ≤ 12) (h11 : z - x ≤ 12) : ((x, y, z) : P) ∈ convexHull ℝ (Set.range solidCorner) := by
''' + emit(tree2, 2, leaf_hull))
# ---- 3. extreme corners: three independent tight inequalities at each corner
names = ['α', 'β', 'γ']
for j, v in enumerate(Fq):
    tight = [i for i, (n, b) in enumerate(SI) if dot(n, v) == b]
    pick = next(tr for tr in itertools.combinations(tight, 3) if det3(*[SI[i][0] for i in tr]) != 0)
    x0, y0, z0 = CORNERS[j]
    s = (f'theorem corner_ext_{j} : (({x0} : ℝ), ({y0} : ℝ), ({z0} : ℝ)) ∈ extremePoints ℝ solidH := by\n'
         f'  rw [mem_extremePoints]\n'
         f'  refine ⟨by simp only [solidH, Set.mem_ofPred_eq]; norm_num, ?_⟩\n'
         f'  rintro ⟨p1, p2, p3⟩ hp ⟨q1, q2, q3⟩ hq ⟨a, b, ha, hb, hab, hv⟩\n'
         f'  simp only [solidH, Set.mem_ofPred_eq] at hp hq\n'
         f'  obtain ⟨hp1, hp2, hp3, hp4, hp5, hp6, hp7, hp8, hp9, hp10, hp11⟩ := hp\n'
         f'  obtain ⟨hq1, hq2, hq3, hq4, hq5, hq6, hq7, hq8, hq9, hq10, hq11⟩ := hq\n')
    for e, i in enumerate(pick):
        n, b = SI[i]
        s += (f'  obtain ⟨e{e}p, e{e}q⟩ := tight_eq ({n[0]}) ({n[1]}) ({n[2]}) ({b}) ha hb hab hv (by dsimp only; linarith) '
              f'(by dsimp only; linarith) (by norm_num)\n')
    s += '  dsimp only at e0p e0q e1p e1q e2p e2q\n'
    s += '  refine ⟨Prod.ext ?_ (Prod.ext ?_ ?_), Prod.ext ?_ (Prod.ext ?_ ?_)⟩ <;> dsimp only <;> linarith\n'
    out.append(s)
out.append('/-- Every listed corner is a corner (an extreme point) of the solid. -/\n'
           'theorem corner_extreme (j : Fin 15) : solidCorner j ∈ extremePoints ℝ solidH := by\n'
           '  fin_cases j\n' + ''.join(f'  · simpa [solidCorner] using corner_ext_{j}\n' for j in range(15)))
open(sys.argv[1], 'w').write('\n'.join(out))
