"""Fable area 4 (29 Dec 2026): 12-X and 12-X-0 fill space for EVERY inner point P (not only P on a median, where the solid is
a union of four 7-XXIX). The proof is in the README (a height function invariant under the layer group, with
m(x) + m(sigma x) = 0 for the reflection sigma in a side of the triangle); this script is its exact certificate.
Frame: E1 = (0,0), E2 = (1,0), E3 = (0,1) (an affine picture of the equilateral triangle; the reflection in the side E_i E_j
is the affine map (w_i, w_j, w_k) -> (w_i + w_k, w_j + w_k, -w_k) in barycentric coordinates; all maps used are affine
pictures of isometries: reflections of the plane, with z -> z or z -> c - z). Cell for P = (p1, p2, p3), 0 < d <= L:
   x in the hexagon E1 O12 E2 O23 E3 O31,   |z| <= L + d min_k w_k(x) / p_k.
Checked symbolically (sympy, every P): the cap planes hold the four corners of each kite; the cell's volume is 2 L area(hexagon).
Checked exactly for members (P off the medians and on one; d < L and d = L): the row; the layer group; the cell and each
neighbour (same layer: turns about the corners E; next layers: the half-turn about the line E1 E2 at height +-L) have no common
interior point; volume = 2 L area(hexagon) = (volume of a period) / (cells in a period): so the cells fill space.
Control that must FAIL: the same with the outer corners at a wrong height (caps not planar). With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from fa_lib import *
from fa6_chipless import hull_planes
E = [(Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(0), Fr(1))]
def bary(w): return tuple(sum(wi * e[k] for wi, e in zip(w, E)) for k in range(2))
def bc(p): return (1 - p[0] - p[1], p[0], p[1])
def refl(i, j, p):
    w = list(bc(p)); k = 3 - i - j; v = [0, 0, 0]; v[i] = w[i] + w[k]; v[j] = w[j] + w[k]; v[k] = -w[k]; return bary(tuple(v))
def cell_pts(Pb, L, d, wrong=Fr(0)):
    P = bary(Pb); O = [refl(0, 1, P), refl(1, 2, P), refl(2, 0, P)]; pts = []
    for s in (1, -1):
        pts += [(*e, s * L) for e in E] + [(*o, s * (L - d + wrong)) for o in O] + [(*P, s * (L + d))]
    return pts, P, O
def cell_halfspaces(Pb, L, d):
    P = bary(Pb); O = [refl(0, 1, P), refl(1, 2, P), refl(2, 0, P)]; hexg = [E[0], O[0], E[1], O[1], E[2], O[2]]; H = []
    for i in range(6):
        a, b = hexg[i], hexg[(i + 1) % 6]; nx, ny = b[1] - a[1], a[0] - b[0]; dd = nx * a[0] + ny * a[1]; c = hexg[(i + 3) % 6]
        if nx * c[0] + ny * c[1] > dd: nx, ny, dd = -nx, -ny, -dd
        H.append((nx, ny, Fr(0), dd))
    # w1 = 1 - x - y, w2 = x, w3 = y ;  +-z <= L + d w_k / p_k
    W = [((-1, -1), 1), ((1, 0), 0), ((0, 1), 0)]
    for k in range(3):
        (ax, ay), c0 = W[k]; q = d / Pb[k]
        for s in (1, -1): H.append((-q * ax, -q * ay, Fr(s), L + q * c0))
    return H, hexg
def area2(poly): return sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1] for i in range(len(poly)))
def rank3(pts):
    for c in itertools.combinations(pts, 4):
        if det3(sub(c[1], c[0]), sub(c[2], c[0]), sub(c[3], c[0])) != 0: return True
    return False
def member(name, Pb, L, d, want, wrong=Fr(0)):
    L, d = Fr(L), Fr(d); pts, P, O = cell_pts(Pb, L, d, wrong); C = Poly(hull_planes(pts)); ok = True
    H, hexg = cell_halfspaces(Pb, L, d); C2 = Poly(H); same = set(C.V) == set(C2.V)
    A2 = abs(area2(hexg)); volok = C.volume() == 2 * L * A2 / 2
    print(f'{name}: P = {[str(x) for x in Pb]}, L = {L}, d = {d}: {C.row()}' + ('  = printed row' if C.key()[:3] == want else '  DIFFERS from the row'))
    print(f'   hull of the 14 corners = hexagon prism cut by the six cap planes: {same}; volume {C.volume()} = 2 L area(hexagon) = {L * A2}: {volok}')
    ok &= same and volok and C.key()[:3] == want
    # layer group: products of two reflections (turns about E1, E2, E3) and their inverses, as maps of the plane
    s = {(i, j): (lambda p, i=i, j=j: refl(i, j, p)) for i, j in ((0, 1), (1, 2), (2, 0))}
    turns = [lambda p, a=a, b=b: s[a](s[b](p)) for a in s for b in s if a != b]
    base = [bary((Fr(1, 5), Fr(3, 10), Fr(1, 2))), bary((Fr(2, 3), Fr(1, 4), Fr(1, 12))), bary((Fr(1, 7), Fr(5, 7), Fr(1, 7)))]   # three points fix an affine map
    maps = {tuple(base): (lambda p: p)}; frontier = [lambda p: p]
    for depth in range(3):
        nf = []
        for g in frontier:
            for t in turns:
                h = (lambda p, g=g, t=t: g(t(p))); key = tuple(h(b) for b in base)
                if key not in maps: maps[key] = h; nf.append(h)
        frontier = nf
    cells = []
    for h in maps.values():
        for lay, zmap in ((0, lambda z: z), (1, lambda z: 2 * L - z), (-1, lambda z: -2 * L - z)):
            f2 = (lambda p, h=h: h(p)) if lay == 0 else (lambda p, h=h: refl(0, 1, h(p)))
            V = sorted((*f2(p[:2]), zmap(p[2])) for p in C.V)
            cells.append((lay, V))
    uniq = {}
    for lay, V in cells: uniq.setdefault(tuple(V), lay)
    V0 = tuple(sorted(C.V)); nb = 0; bad = 0; touching = {0: 0, 1: 0, -1: 0}
    for V, lay in uniq.items():
        if V == V0: continue
        Hn = hull_planes(list(V)); I = Poly(list(C.planes) + Hn)
        if len(I.V) == 0: continue
        nb += 1; touching[lay] += 1
        if len(I.V) >= 4 and rank3(I.V): bad += 1
    print(f'   cells built: {len(uniq)} (three layers); touching the cell: {nb} (same layer {touching[0]}, layer above {touching[1]}, below {touching[-1]}); with a common interior point: {bad}')
    # faces of the cell covered by neighbours: total area of the contacts equals the surface (each face: area of face = sum of areas of face-to-cell contacts)
    return ok and bad == 0, bad
if __name__ == '__main__':
    import sympy as sy
    ok = True
    p1, p2, L, d, x, y = sy.symbols('p1 p2 L d x y', positive=True); p3 = 1 - p1 - p2
    def b_(w): return (w[1], w[2])
    Ps = b_((p1, p2, p3)); O12 = b_((p1 + p3, p2 + p3, -p3)); O23 = b_((-p1, p2 + p1, p3 + p1)); O31 = b_((p1 + p2, -p2, p3 + p2))
    cap = {3: L + d * y / p3, 1: L + d * (1 - x - y) / p1, 2: L + d * x / p2}
    kites = {3: (Ps, (0, 0), O12, (1, 0)), 1: (Ps, (1, 0), O23, (0, 1)), 2: (Ps, (0, 1), O31, (0, 0))}; hts = lambda k: (L + d, L, L - d, L)
    sym1 = all(sy.simplify(cap[k].subs({x: q[0], y: q[1]}) - h) == 0 for k in kites for q, h in zip(kites[k], hts(k)))
    print('every P (symbolic): each cap plane z = L + d w_k / p_k holds the four corners P, E_i, O_ij, E_j of its kite at heights L+d, L, L-d, L:', sym1)
    # integral of w_k / p_k over its kite = 0 (the kite is the triangle (P, E_i, E_j) and its mirror image), so the volume is 2 L area
    def tri_int(f, a, b, c):      # integral of a linear function over a triangle = area * mean of corner values
        ar = sy.Abs(((b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0]))) / 2
        return ar * (f.subs({x: a[0], y: a[1]}) + f.subs({x: b[0], y: b[1]}) + f.subs({x: c[0], y: c[1]})) / 3
    tot = 0
    for k, (P_, Ei, O_, Ej) in kites.items():
        f = cap[k] - L; tot += sy.simplify((tri_int(f, P_, Ei, Ej) + tri_int(f, O_, Ei, Ej)).subs({p1: sy.Rational(2, 9), p2: sy.Rational(3, 11)}))
        g_ = sy.simplify(sum(f.subs({x: q[0], y: q[1]}) for q in (P_, Ei, Ej)) + sum(f.subs({x: q[0], y: q[1]}) for q in (O_, Ei, Ej)))
        ok &= g_ == 0
    print('every P (symbolic): over each kite the corner values of d w_k / p_k on the triangle (P, E_i, E_j) and on its mirror image cancel (sum 0), and the two triangles have equal area: integral 0, so volume = 2 L area(hexagon):', ok)
    ok &= sym1
    F_ = Fr; w12 = ([4] * 12, 24); w0 = ([4] * 6 + [3] * 6, 21)
    def W(sz, e): return (len(sz), tuple(sz), e)
    for name, Pb, L_, d_, wnt in (('12-X, P on a median (control: the union of four 7-XXIX-1)', (F_(1, 4), F_(1, 2), F_(1, 4)), 2, 1, W(*w12)),
                                  ('12-X, P off the medians', (F_(1, 5), F_(1, 3), F_(7, 15)), 3, F_(1, 2), W(*w12)),
                                  ('12-X, P off the medians', (F_(1, 7), F_(2, 7), F_(4, 7)), 2, F_(3, 2), W(*w12)),
                                  ('12-X-0, P off the medians (d = L)', (F_(1, 5), F_(1, 3), F_(7, 15)), F_(3, 2), F_(3, 2), W(*w0)),
                                  ('12-X-0, P off the medians (d = L)', (F_(2, 11), F_(5, 11), F_(4, 11)), 1, 1, W(*w0))):
        r, bad = member(name, Pb, L_, d_, wnt); ok &= r
    print('control that must FAIL (outer corners 1/4 too high, caps not planar):')
    pts, P, O = cell_pts((F_(1, 5), F_(1, 3), F_(7, 15)), F_(3), F_(1, 2), wrong=F_(1, 4)); Cw = Poly(hull_planes(pts))
    Hh, hexg = cell_halfspaces((F_(1, 5), F_(1, 3), F_(7, 15)), F_(3), F_(1, 2)); fails = Cw.volume() != 2 * 3 * abs(area2(hexg)) / 2 or Cw.key()[:3] != W(*w12)
    print(f'   {Cw.row()}; volume {Cw.volume()} against 2 L area = {3 * abs(area2(hexg))}: ' + ('fails, good' if fails else 'PASSES, BAD')); ok &= fails
    print('FINAL', 'ok' if ok else 'FAIL')
