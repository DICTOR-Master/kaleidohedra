# DICTO · dictospheres.com — Step 5, exact: the keyed fcc tiling carried along the Bain path to bcc, and at the Nishiyama–Wassermann
# (NW) and Kurdjumov–Sachs (KS) orientations (DICTO 8 Dec 2026, metal additions point 5). With Claude (Anthropic).
# fcc sites: integer (x, y, z) with x + y + z even (cube edge 2, nearest neighbours (±1, ±1, 0) and permutations). The Bain path is the
# linear map shrinking z; equivalently the same coordinates under the metric diag(1, 1, λ), λ from 1 (fcc) to 1/2 (bcc). Every inner
# product is rational for rational λ. The stacking axis of the keyed tiling is [111]; its layers are the planes x + y + z = 2k.
# Checks (exact):
#  (a) shells: λ = 1 gives 12 neighbours (fcc); λ = 1/2 gives 8 + 6 (bcc: cube edge² 2 along (1,1,0), (1,-1,0), (0,0,2), body centre
#      (1,0,1)); control: an intermediate λ = 3/4 is neither (must FAIL both tests);
#  (b) the carried keyed cell (the RD, coordinates unchanged) at λ = 1/2 against the bcc Voronoi cell (truncated octahedron): which
#      neighbours its 12 faces touch;
#  (c) the layers: in-plane Gram [[2, -1], [-1, 1 + λ]] (det 1 + 2λ), spacing, and the in-plane offset of consecutive layers (the part
#      of the step between layers lying in the layer, in the basis (1,-1,0), (0,1,-1)) as a function of λ: 1/3-type at fcc, 1/2-type at
#      bcc (two-layer repeat of bcc's densest planes): exactly (1/(2λ+1), 2/(2λ+1));
#  (d) NW and KS: with r = a_bcc/a_fcc, the Bain stretch U = diag(√2 r, √2 r, r) (cube frames) restricted to the (111) layer has the
#      principal directions [1-10] and [11-2] with stretches √2 r and 2r/√3 (ratio √(3/2) for every r); U carries [1-10] to a cube axis
#      of bcc (NW) and [-101] to a body diagonal (KS); the NW and KS deformations differ by a turn about the layer normal of angle
#      θ = 60° − arccos(1/√3), cos θ = (1 + √6)/(2√3); no r gives the NW layer pair a common two-dimensional period.
import itertools, sympy as sp
from fractions import Fraction as Fr

def shells(lam, R=3):
    d = {}
    for x, y, z in itertools.product(range(-R, R + 1), repeat=3):
        if (x + y + z) % 2 or (x, y, z) == (0, 0, 0): continue
        q = x * x + y * y + lam * z * z; d.setdefault(q, []).append((x, y, z))
    ks = sorted(d); return [(k, len(d[k])) for k in ks[:3]], d

ok = True
for lam in (Fr(1), Fr(1, 2), Fr(3, 4)):
    sh, d = shells(lam)
    fcc = sh[0] == (2, 12); bcc = sh[0] == (Fr(3, 2), 8) and sh[1] == (2, 6)
    print(f'λ = {lam}: first shells (squared distance, count) {[(str(a), b) for a, b in sh]}; fcc: {fcc}; bcc: {bcc}')
    if lam == 1: ok &= fcc
    if lam == Fr(1, 2): ok &= bcc
    if lam == Fr(3, 4): ok &= not fcc and not bcc
# bcc cube at λ = 1/2: (1,1,0), (1,-1,0), (0,0,2) orthogonal, squared length 2; body centre (1,0,1)
g = lambda u, v, lam: u[0] * v[0] + u[1] * v[1] + lam * u[2] * v[2]
cube = [(1, 1, 0), (1, -1, 0), (0, 0, 2)]; h = Fr(1, 2)
orth = all(g(cube[i], cube[j], h) == (2 if i == j else 0) for i in range(3) for j in range(3))
centre_ok = tuple(sum(c[i] for c in cube) / 2 for i in range(3)) == (1, 0, 1)
print(f'bcc cube at λ = 1/2: edges orthogonal, squared length 2: {orth}; body centre (1,0,1): {centre_ok}'); ok &= orth and centre_ok
# (b) the carried RD: faces toward the 12 fcc neighbours; at λ = 1/2 which shells they reach; the bcc Voronoi cell's faces
nn = [v for v in itertools.product((-1, 0, 1), repeat=3) if sorted(map(abs, v)) == [0, 1, 1]]
reach = {}
for v in nn: reach.setdefault(g(v, v, h), []).append(v)
print(f'carried keyed RD at λ = 1/2: its 12 faces reach {[(str(k), len(v)) for k, v in sorted(reach.items())]} '
      f'(bcc first shell 8 at 3/2, second shell 6 at 2: the RD reaches 8 + 4; it misses (0,0,±2))')
ok &= sorted((k, len(v)) for k, v in reach.items()) == [(Fr(3, 2), 8), (Fr(2), 4)]
# the bcc Voronoi cell has 14 faces (8 hexagons toward the first shell, 6 squares toward the second): exact by half-spaces
_, D = shells(h); cand = D[Fr(3, 2)] + D[Fr(2)]
def vor(cands, lam):
    pl = [((v[0], v[1], lam * v[2]), g(v, v, lam) / 2) for v in cands]; C = []
    for a, b, c in itertools.combinations(range(len(pl)), 3):
        M = sp.Matrix([pl[a][0], pl[b][0], pl[c][0]])
        if M.det() == 0: continue
        x = M.LUsolve(sp.Matrix([pl[a][1], pl[b][1], pl[c][1]]))
        x = tuple(sp.Rational(e) for e in x)
        if x in C: continue
        if all(sum(n[i] * x[i] for i in range(3)) <= dd for n, dd in pl): C.append(x)
    faces = [v for v, (n, dd) in zip(cands, pl) if sum(1 for x in C if sum(n[i] * x[i] for i in range(3)) == dd) >= 3]
    return C, faces
Cb, Fb = vor(cand, h)
print(f'bcc Voronoi cell (λ = 1/2): {len(Cb)} corners, {len(Fb)} faces (truncated octahedron: 24, 14): {len(Cb) == 24 and len(Fb) == 14}')
ok &= len(Cb) == 24 and len(Fb) == 14
RDc = sorted(set([tuple(sp.Rational(s) for s in p) for p in itertools.permutations((1, 0, 0))] + [tuple(-sp.Rational(s) for s in p) for p in itertools.permutations((1, 0, 0))]) |
             {tuple(sp.Rational(s, 2) for s in v) for v in itertools.product((-1, 1), repeat=3)})
print(f'the carried keyed cell is the bcc Voronoi cell: {sorted(RDc) == sorted(Cb)} (it is not: same volume, a different fundamental cell)')
ok &= sorted(RDc) != sorted(Cb)
# (c) layers and offsets along the path
L = sp.Symbol('lambda', positive=True)
b1, b2 = sp.Matrix([1, -1, 0]), sp.Matrix([0, 1, -1]); Gm = sp.diag(1, 1, L)
Gin = sp.Matrix([[ (b1.T * Gm * b1)[0], (b1.T * Gm * b2)[0]], [(b2.T * Gm * b1)[0], (b2.T * Gm * b2)[0]]])
step = sp.Matrix([1, 1, 0])                                   # from layer 0 (sum 0) to layer 1 (sum 2)
rhs = sp.Matrix([(b1.T * Gm * step)[0], (b2.T * Gm * step)[0]]); coef = sp.simplify(Gin.inv() * rhs)
# reduce modulo the in-plane lattice to the representative of smallest norm is not needed: report the coefficients
print(f'layer Gram {Gin.tolist()}, det {sp.factor(Gin.det())}; in-plane part of the step (1,1,0) in the basis (1,-1,0), (0,1,-1): {[sp.factor(c) for c in coef]}')
c1 = [sp.nsimplify(c.subs(L, 1)) for c in coef]; c2 = [sp.nsimplify(c.subs(L, sp.Rational(1, 2))) for c in coef]
print(f'   at fcc (λ = 1): {c1}; at bcc (λ = 1/2): {c2}')
ok &= c1 == [sp.Rational(1, 3), sp.Rational(2, 3)] and c2 == [sp.Rational(1, 2), 1]
# two steps at bcc: 2·(in-plane offset) is a lattice vector there (two-layer repeat), and three steps at fcc (three-layer repeat)
ok &= all((2 * c).is_integer for c in c2) and all((3 * c).is_integer for c in c1) and not all((2 * c).is_integer for c in c1)
# (d) NW and KS
r = sp.Symbol('r', positive=True); U = sp.diag(sp.sqrt(2) * r, sp.sqrt(2) * r, r)
u1, u2 = sp.Matrix([1, -1, 0]), sp.Matrix([1, 1, -2])
s1 = sp.simplify((U * u1).norm() / u1.norm()); s2 = sp.simplify((U * u2).norm() / u2.norm()); orthimg = sp.simplify((U * u1).dot(U * u2))
print(f'Bain stretch on the (111) layer: along [1-10] {s1}, along [11-2] {s2}, images orthogonal: {orthimg == 0}; ratio {sp.simplify(s1 / s2)}')
ok &= sp.simplify(s1 - sp.sqrt(2) * r) == 0 and sp.simplify(s2 - 2 * r / sp.sqrt(3)) == 0 and orthimg == 0
bain = lambda v: tuple(str(x) for x in (Fr(v[0] + v[1], 2), Fr(v[0] - v[1], 2), Fr(v[2], 2)))   # fcc cube coordinates (edge 2) -> bcc cube coordinates (edge 1)
print(f'Bain correspondence: [1-10]f -> {bain((1, -1, 0))} (a bcc cube axis: NW); [-101]f -> {bain((-1, 0, 1))} (half a body diagonal: KS); '
      f'plane (111)f -> bcc plane X + Z = const (a {{110}} plane)')
nf = sp.Matrix([1, 1, 1]); dKS, dNW = sp.Matrix([-1, 0, 1]), sp.Matrix([1, -1, 0])
ang_f = sp.acos(dKS.dot(dNW) / (dKS.norm() * dNW.norm())); ang_b = sp.acos((U * dKS).dot(U * dNW) / ((U * dKS).norm() * (U * dNW).norm()))
theta = sp.simplify(ang_b - ang_f)
cos_t = sp.nsimplify(sp.simplify(sp.cos(sp.pi / 3 - sp.acos(1 / sp.sqrt(3)))))
print(f'angle [-101]^[1-10]: fcc {sp.simplify(ang_f)} = {float(ang_f) * 180 / 3.141592653589793:.4f}°, after U {sp.simplify(ang_b)} = {float(ang_b) * 180 / 3.141592653589793:.4f}° '
      f'(independent of r); NW and KS differ by θ = {float(theta) * 180 / 3.141592653589793:.4f}°, cos θ = {sp.radsimp(cos_t)} '
      f'= (1 + √6)/(2√3): {sp.simplify(cos_t - (1 + sp.sqrt(6)) / (2 * sp.sqrt(3))) == 0}')
ok &= sp.simplify(cos_t - (1 + sp.sqrt(6)) / (2 * sp.sqrt(3))) == 0
# meteorite iron values used in the Frustruus study (a_f 3.59 Å, a_b 2.866 Å): the two stretches
rv = sp.Rational(2866, 3590)
print(f'with a_f = 3.59 Å, a_b = 2.866 Å (r = {rv}): stretches {float(s1.subs(r, rv)):.5f} and {float(s2.subs(r, rv)):.5f}')
# commensurability of the NW layer pair: a common 2D period needs both √2 r and 2r/√3 rational (the two rectangular repeats), so
# their ratio √(3/2) rational: impossible. Exact check that √(3/2) is irrational: 3/2 is not a square of a rational.
irr = not sp.Rational(3, 2).is_integer and sp.sqrt(sp.Rational(3, 2)).is_rational is False
print(f'√(3/2) irrational: {irr}: no ratio r gives the NW layers a common two-dimensional period')
ok &= irr
print('FINAL ok' if ok else 'FINAL FAIL')
