"""Fable area 7a (29 Dec 2026): which tiling pentagons of Reinhardt's types 1-5 group into a convex polygon that tiles by
translations (a parallelogram or a centrally symmetric hexagon)? Then the right prism over the pentagon is a part of a Fedorov
prism (parallelepiped or hexagonal prism). Exact: rationals for types 1, 2, 4; the field Q(sqrt 3) for types 3, 5.
For each member: the tiling is generated from the pentagon by the listed isometries and CHECKED to be a tiling (no two tiles
overlap; the number of tiles per translation cell times the pentagon's area equals the cell's area). Then ALL convex unions of
at most N tiles that contain a given tile are listed (the tiling is tile-transitive, so one seed is enough): a convex union
containing a set S of tiles contains every tile that meets the interior of the convex hull of S, so the convex unions are
reached from the seed by adding one touching tile and closing up; branches that pass N tiles are cut. Each convex union is
tested: parallelogram, or hexagon with a centre of symmetry. With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from dc_lib import QF, sgn
R3 = QF(0, 1, 3)
def cr(a, b): return a[0] * b[1] - a[1] * b[0]
def sb(a, b): return (a[0] - b[0], a[1] - b[1])
def ad(a, b): return (a[0] + b[0], a[1] + b[1])
def app(g, p): M, t = g; return (M[0][0] * p[0] + M[0][1] * p[1] + t[0], M[1][0] * p[0] + M[1][1] * p[1] + t[1])
def comp(g, h):
    M, t = g; N, u = h
    MN = ((M[0][0]*N[0][0] + M[0][1]*N[1][0], M[0][0]*N[0][1] + M[0][1]*N[1][1]), (M[1][0]*N[0][0] + M[1][1]*N[1][0], M[1][0]*N[0][1] + M[1][1]*N[1][1]))
    return (MN, app(g, u))
def rot_about(R, c): t = sb(c, app((R, (0, 0)), c)); return (R, t)
I2 = ((Fr(1), Fr(0)), (Fr(0), Fr(1))); HT = ((Fr(-1), Fr(0)), (Fr(0), Fr(-1))); R90 = ((Fr(0), Fr(-1)), (Fr(1), Fr(0)))
h = Fr(1, 2); R60 = ((h, -R3 * h), (R3 * h, h)); R120 = ((-h, -R3 * h), (R3 * h, -h)); Rm120 = ((-h, R3 * h), (-R3 * h, -h))
def mid(a, b): return ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
def area2(P): return sum(cr(P[i], P[(i + 1) % len(P)]) for i in range(len(P)))
def is_convex(P): n = len(P); return all(sgn(cr(sb(P[(i + 1) % n], P[i]), sb(P[(i + 2) % n], P[(i + 1) % n]))) > 0 for i in range(n))
def hull(pts):
    pts = sorted(set(pts))
    if len(pts) < 3: return pts
    def half(ps):
        out = []
        for p in ps:
            while len(out) >= 2 and sgn(cr(sb(out[-1], out[-2]), sb(p, out[-1]))) <= 0: out.pop()
            out.append(p)
        return out
    lo = half(pts); up = half(pts[::-1]); return lo[:-1] + up[:-1]
def sep(A, B, strict):
    """is there an edge line of A (counter-clockwise) with all of B outside (on the line allowed when not strict)"""
    n = len(A)
    for i in range(n):
        p, q = A[i], A[(i + 1) % n]; d = sb(q, p)
        if all((sgn(cr(d, sb(x, p))) < 0) if strict else (sgn(cr(d, sb(x, p))) <= 0) for x in B): return True
    return False
def interiors_meet(A, B): return not (sep(A, B, False) or sep(B, A, False))
def touch(A, B): return not (sep(A, B, True) or sep(B, A, True))
def fl(x): return float(x.a) + float(x.b) * x.d ** .5 if isinstance(x, QF) else float(x)
def study(name, P, gens, N, Rw, expect):
    assert is_convex(P), name
    gens = gens + [inverse(g) for g in gens]
    cen = lambda Q: (sum(fl(p[0]) for p in Q) / 5, sum(fl(p[1]) for p in Q) / 5)
    c0 = cen(P); diam = max(((fl(p[0]) - fl(q[0])) ** 2 + (fl(p[1]) - fl(q[1])) ** 2) ** .5 for p in P for q in P)
    tiles = {frozenset(P): (tuple(P), (I2, (Fr(0), Fr(0))))}; queue = [(I2, (Fr(0), Fr(0)))]
    while queue:
        g = queue.pop()
        for s in gens:
            g2 = comp(g, s); Q = tuple(app(g2, p) for p in P); k = frozenset(Q)
            c = cen(Q)
            if k in tiles or ((c[0] - c0[0]) ** 2 + (c[1] - c0[1]) ** 2) ** .5 > Rw * diam: continue
            tiles[k] = (Q, g2); queue.append(g2)
    T = [v[0] for v in tiles.values()]; G = [v[1] for v in tiles.values()]
    T = [q if sgn(area2(q)) > 0 else q[::-1] for q in T]
    C = [cen(q) for q in T]; nt = len(T)
    near = lambda i, j: ((C[i][0] - C[j][0]) ** 2 + (C[i][1] - C[j][1]) ** 2) ** .5 < 1.01 * diam
    # tiling check 1: no overlaps
    ov = sum(1 for i in range(nt) for j in range(i) if near(i, j) and interiors_meet(T[i], T[j]))
    # tiling check 2: density. translations = elements with linear part I; tiles per cell = number of linear parts
    Ms = set(g[0] for g in G); tr = [g[1] for g in G if g[0] == I2 and (g[1][0] != 0 or g[1][1] != 0)]
    best = None
    for u, v in itertools.combinations(tr, 2):
        d = cr(u, v)
        if d == 0: continue
        d = d if sgn(d) > 0 else -d
        if best is None or d < best: best = d
    a2 = area2(T[0]); dens = best is not None and best * 2 == a2 * len(Ms) * 2 and True
    dens = best is not None and (best + best) == a2 * len(Ms)
    print(f'{name}: {nt} tiles in the window; overlaps {ov}; orientations {len(Ms)}; cell area {best} = {len(Ms)} x pentagon area {a2 / 2}: {dens}')
    ok = ov == 0 and dens
    inner = [((C[i][0] - c0[0]) ** 2 + (C[i][1] - c0[1]) ** 2) ** .5 < (Rw - 2.2) * diam for i in range(nt)]
    seed = next(i for i in range(nt) if frozenset(T[i]) == frozenset(P))
    def closure(S):
        S = set(S)
        while True:
            H = hull([p for i in S for p in T[i]]); 
            if area2(H) == a2 * len(S): return frozenset(S), H
            hb = (min(fl(p[0]) for p in H), max(fl(p[0]) for p in H), min(fl(p[1]) for p in H), max(fl(p[1]) for p in H))
            add_ = [j for j in range(nt) if j not in S and hb[0] - diam < C[j][0] < hb[1] + diam and hb[2] - diam < C[j][1] < hb[3] + diam and interiors_meet(T[j], H)]
            S.update(add_)
            if len(S) > N: return None, None
            if not all(inner[i] for i in S): return 'window', None
    seen = {frozenset([seed]): hull(list(T[seed]))}; queue = [frozenset([seed])]; window = 0; cut = 0
    while queue:
        Z = queue.pop(); H = seen[Z]
        hb = (min(fl(p[0]) for p in H), max(fl(p[0]) for p in H), min(fl(p[1]) for p in H), max(fl(p[1]) for p in H))
        for j in range(nt):
            if j in Z or not (hb[0] - diam < C[j][0] < hb[1] + diam and hb[2] - diam < C[j][1] < hb[3] + diam) or not touch(T[j], H): continue
            Z2, H2 = closure(Z | {j})
            if Z2 is None: cut += 1; continue
            if Z2 == 'window': window += 1; continue
            if Z2 not in seen: seen[Z2] = H2; queue.append(Z2)
    stat = {}; par = []
    for Z, H in seen.items():
        m = len(H); kind = ''
        if m == 4 and ad(H[0], H[2]) == ad(H[1], H[3]): kind = 'parallelogram'
        if m == 6 and ad(H[0], H[3]) == ad(H[1], H[4]) == ad(H[2], H[5]): kind = 'centrally symmetric hexagon'
        stat[(len(Z), m)] = stat.get((len(Z), m), 0) + 1
        if kind: par.append((len(Z), kind, H))
    print(f'   convex unions of at most {N} tiles containing the seed: {len(seen)}  (tiles, corners): count  ' + ', '.join(f'({k[0]}, {k[1]}): {v}' for k, v in sorted(stat.items())) + f'; branches cut above {N} tiles: {cut}; branches leaving the window: {window}')
    for n_, kind, H in sorted(par, key=lambda x: x[0])[:4]:
        print(f'   GROUPS: {n_} tiles make a {kind}, corners ' + ' '.join('(%.4f, %.4f)' % (fl(p[0]), fl(p[1])) for p in H))
    got = sorted(set(n_ for n_, kind, H in par))
    print(f'   => {name}: ' + (f'groups (sizes {got})' if par else f'no parallelogram and no centrally symmetric hexagon among the convex unions of at most {N} tiles') + ('' if window == 0 else '  [WINDOW TOO SMALL]'))
    ok &= window == 0 and (bool(par) == expect)
    return ok
def inverse(g):
    M, t = g; d = M[0][0] * M[1][1] - M[0][1] * M[1][0]      # +-1
    Mi = ((M[1][1] / d, -M[0][1] / d), (-M[1][0] / d, M[0][0] / d)); return (Mi, tuple(-x for x in app((Mi, (0, 0)), t)))
def glide_onto(c, d_, e, a):
    """the orientation-reversing isometry with c -> e, d_ -> a"""
    u = sb(d_, c); v = sb(a, e); n = u[0] * u[0] + u[1] * u[1]
    p = (u[0] * v[0] - u[1] * v[1]) / n; q = (u[1] * v[0] + u[0] * v[1]) / n; M = ((p, q), (q, -p))
    return (M, sb(e, app((M, (0, 0)), c)))
def type2_member(tA, tB, tC, e_len=None, c_eq_e=False):
    """directions of the sides a (E->A), b, c, d, e by exterior turns with rational sines; a = d = 1; closure gives b, c (and e)"""
    def turn(u, t): return (u[0] * t[0] - u[1] * t[1], u[1] * t[0] + u[0] * t[1])
    tD = (-(tA[0] * tB[0] - tA[1] * tB[1]), tA[1] * tB[0] + tA[0] * tB[1])         # pi - tA - tB
    ua = (Fr(1), Fr(0)); ub = turn(ua, tA); uc = turn(ub, tB); ud = turn(uc, tC); ue = turn(ud, tD)
    tE = (-tC[0], tC[1]); assert turn(ue, tE) == ua
    # ua + ud + b ub + c uc + e ue = 0
    r = (-(ua[0] + ud[0]), -(ua[1] + ud[1]))
    if c_eq_e:
        w = ad(uc, ue); dt = cr(ub, w); b = cr(r, w) / dt; c = cr(ub, r) / dt; e_len = c
    else:
        r = (r[0] - e_len * ue[0], r[1] - e_len * ue[1]); dt = cr(ub, uc); b = cr(r, uc) / dt; c = cr(ub, r) / dt
    E = (Fr(0), Fr(0)); A = ad(E, ua); B = ad(A, (b * ub[0], b * ub[1])); C = ad(B, (c * uc[0], c * uc[1])); D = ad(C, ud)
    assert ad(D, (e_len * ue[0], e_len * ue[1])) == E and b > 0 and c > 0 and e_len > 0
    return [A, B, C, D, E], (b, c, e_len)
if __name__ == '__main__':
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 12; Rw = float(sys.argv[2]) if len(sys.argv) > 2 else 7.0; ok = True
    which = sys.argv[3].split(',') if len(sys.argv) > 3 else ['1', '2', '2e', '3', '4', '5']
    f = lambda x, y: (Fr(x), Fr(y))
    if '1' in which:      # type 1: D + E = pi (CD parallel to EA)
        A, B, C, D, E = f(0, 0), f(4, 0), f(6, 3), f(5, 5), f(-2, 4)
        ok &= study('type 1 (control: must group, two tiles)', [A, B, C, D, E], [(HT, tuple(2 * x for x in mid(D, E))), (HT, tuple(2 * x for x in mid(A, B))), (HT, tuple(2 * x for x in mid(B, C)))], N, Rw, True)
    T35, T513, T725 = (Fr(3, 5), Fr(4, 5)), (Fr(5, 13), Fr(12, 13)), (Fr(7, 25), Fr(24, 25))
    if '2' in which:      # type 2: C + E = pi, a = d; generic member
        P, (b, c, e) = type2_member(T35, T513, T725, e_len=Fr(3, 4)); A, B, C, D, E = P
        print(f'type 2 member: a = d = 1, b = {b}, c = {c}, e = {e}')
        ok &= study('type 2, generic member (c != e)', P, [(HT, tuple(2 * x for x in mid(A, B))), glide_onto(C, D, E, A)], N, Rw, False)
    if '2e' in which:     # type 2 with c = e
        P, (b, c, e) = type2_member(T35, T513, T725, c_eq_e=True); A, B, C, D, E = P
        print(f'type 2 member with c = e: a = d = 1, b = {b}, c = e = {c}')
        ok &= study('type 2, member with c = e', P, [(HT, tuple(2 * x for x in mid(A, B))), glide_onto(C, D, E, A)], N, Rw, True)
    if '3' in which:      # type 3: A = C = D = 120, a = b, d = c + e: a third of the regular hexagon, pinwheel parameter s
        s = Fr(2, 7); hx = [(Fr(1), Fr(0) * R3), (Fr(1, 2), R3 / 2), (Fr(-1, 2), R3 / 2), (Fr(-1), Fr(0) * R3)]
        X0 = (hx[0][0] + s * (hx[1][0] - hx[0][0]), hx[0][1] + s * (hx[1][1] - hx[0][1])); X2 = (hx[2][0] + s * (hx[3][0] - hx[2][0]), hx[2][1] + s * (hx[3][1] - hx[2][1]))
        O = (Fr(0), Fr(0) * R3); P = [O, X0, hx[1], hx[2], X2]
        ok &= study('type 3, member s = 2/7', P, [rot_about(R120, O), rot_about(R120, hx[1])], N, Rw, True)
    if '4' in which:      # type 4: A = C = 90, a = b, c = d
        A, B, C, D, E = f(0, 0), f(3, 0), f(6, 1), f(5, 4), f(0, 3)
        ok &= study('type 4, member (0,0) (3,0) (6,1) (5,4) (0,3)', [A, B, C, D, E], [rot_about(R90, A), rot_about(R90, C)], N, Rw, True)
    if '5' in which:      # type 5: A = 60, C = 120, a = b, c = d
        A = (Fr(0), Fr(0) * R3); B = (Fr(3), Fr(0) * R3); E = (Fr(3, 2), R3 * Fr(3, 2)); C = (Fr(5), Fr(1) + 0 * R3)
        D = ad(C, app((Rm120, (0, 0)), sb(B, C)))
        ok &= study('type 5, member a = 3, C = (5, 1)', [A, B, C, D, E], [rot_about(R60, A), rot_about(R120, C)], N, Rw, False)
    print('FINAL', 'ok' if ok else 'FAIL')
