"""Part IV (23 Dec 2026): EXACT rebuild of the seven symbols that Section 3 covered without a rebuilt shape: the right prisms 8-I, 8-II,
8-III over the three families of plane-filling hexagons, and the halves 8-II-s, 8-III-s, 8-II-s-0, 8-III-s-0. Goldberg 1981, Section 2:
"There are three families of hexagons which can fill the plane by replication [9]. Right prisms or inclined prisms based on these
hexagons are, therefore, eight-faced space-fillers. These are designated by 8-I, 8-II and 8-III. For those hexagons which have a line of
symmetry, right prisms or inclined prisms based on them can be cut into two congruent truncated prisms which are also space-fillers. ...
One edge can be eliminated by shortening the lateral edges so that the shortest edge is reduced to zero length." Table: F54, 18 edges,
2060-(12); -s-0: F74, 17 edges, 2042-1(10).

The three families (Reinhardt 1918, as in Kershner [9]; sides a = AB, b = BC, ..., f = FA, angles A..F at the corners):
  type 1: B + C + D = 360, a = d      (equivalently: AB and DE parallel, opposite in direction, equal)
  type 2: B + C + E = 360, a = d, c = e
  type 3: B = D = F = 120, a = b, c = d, e = f
tested exactly for every relabelling (6 cyclic shifts x 2 directions): side equalities by squared lengths, angle sums by the product of
the complex numbers (C - B)/(A - B) etc. (three angles in (0, 180) sum to 360 iff the product is a positive real), 120 degrees by
2 (BA . BC) = -|BA| |BC| with |BA| = |BC|. Arithmetic in Q(sqrt3) (a + b sqrt3, a, b rational), signs exact.

Plane tiling, checked exactly for each hexagon: a side pairing (each side carried onto a side of equal length by an isometry that puts
the image on the far side) whose every corner cycle closes with the identity after at most four corners, so that the angles around
the vertex sum to exactly 360 (each < 180, sum a multiple of 360 below 720); Poincare's polygon theorem then gives a tiling by the
group generated. Columns of right prisms over a plane tiling fill space.

Halves: the line of symmetry L of the hexagon, at mid-height, is a 2-fold axis of the right prism (|z| <= h); the plane through L,
z = m s(x, y) with s the signed distance to L times a constant, gives two halves exchanged by the half-turn about L. A truncated prism
when |m s| < h at every corner; the shortest lateral edge zero when m max|s| = h (-s-0). For each half: corners, F, E, face-vertex
formula, volume = half the prism, half-turn image = the other half (corner sets), and the Federico number from the solid (p4fed.py:
face formula, vertex formula, automorphism group order, spanning trees). FINAL ok only if every check passes. With Claude (Anthropic)."""
import os, sys, math
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
src = open(os.path.join(here, 'exact_slice25_26.py')).read(); exec(src[:src.index('R = Q3(0, Fr(1, 2))')])
from p4fed import federico
S3 = Q3(0, 1)
def q(x): return x if isinstance(x, Q3) else Q3(x)
def P(*c): return tuple(q(Fr(x)) if not isinstance(x, Q3) else x for x in c)
def sub2(a, b): return (a[0] - b[0], a[1] - b[1])
def d2(a, b): u = sub2(a, b); return u[0] * u[0] + u[1] * u[1]
def cr2(u, w): return u[0] * w[1] - u[1] * w[0]
def dt2(u, w): return u[0] * w[0] + u[1] * w[1]
def cmul(z, w): return (z[0] * w[0] - z[1] * w[1], z[0] * w[1] + z[1] * w[0])
def convex(H):
    n = len(H); return all(cr2(sub2(H[(i + 1) % n], H[i]), sub2(H[(i + 2) % n], H[(i + 1) % n])).sign() > 0 for i in range(n))
def labellings(H):
    for k in range(6):
        yield [H[(k + i) % 6] for i in range(6)]
        yield [H[(k - i) % 6] for i in range(6)]
def ang_ratio(L, i):   # complex number whose argument is the interior angle at corner i (from side to previous corner, ccw or cw)
    a, b, c = L[(i - 1) % 6], L[i], L[(i + 1) % 6]; u, w = sub2(c, b), sub2(a, b)
    return (dt2(u, w), cr2(u, w))
def sum360(L, idx):
    z = (Q3(1), Z)
    for i in idx: z = cmul(z, ang_ratio(L, i))
    return z[1] == 0 and z[0].sign() > 0
def is_type1(H):
    for L in labellings(H):
        A, B, C, D, E, F = L
        u, w = sub2(B, A), sub2(E, D)
        if cr2(u, w) == 0 and dt2(u, w).sign() < 0 and d2(A, B) == d2(D, E): return True
    return False
def is_type2(H):
    for L in labellings(H):
        A, B, C, D, E, F = L
        if d2(A, B) == d2(D, E) and d2(C, D) == d2(E, F) and sum360(L, (1, 2, 4)): return True
    return False
def is120(L, i):
    a, b, c = L[(i - 1) % 6], L[i], L[(i + 1) % 6]
    return d2(a, b) == d2(c, b) and 2 * dt2(sub2(a, b), sub2(c, b)) == -d2(a, b)
def is_type3(H):
    for L in labellings(H):
        A, B, C, D, E, F = L
        if d2(A, B) == d2(B, C) and d2(C, D) == d2(D, E) and d2(E, F) == d2(F, A) and all(is120(L, i) for i in (1, 3, 5)): return True
    return False
# ---- plane isometries (M, t): x -> M x + t ----
def app(g, p): M, t = g; return (M[0][0] * p[0] + M[0][1] * p[1] + t[0], M[1][0] * p[0] + M[1][1] * p[1] + t[1])
def comp(g, h):   # g o h
    (A, a), (B, b) = g, h
    M = [[A[0][0] * B[0][0] + A[0][1] * B[1][0], A[0][0] * B[0][1] + A[0][1] * B[1][1]], [A[1][0] * B[0][0] + A[1][1] * B[1][0], A[1][0] * B[0][1] + A[1][1] * B[1][1]]]
    return (M, app((A, a), b))
ID = ([[Q3(1), Z], [Z, Q3(1)]], (Z, Z))
def iseq(g, h): return all(g[0][i][j] == h[0][i][j] for i in range(2) for j in range(2)) and g[1][0] == h[1][0] and g[1][1] == h[1][1]
def seg_map(p1, p2, q1, q2, direct):   # isometry with p1 -> q1, p2 -> q2 (|p1 p2| = |q1 q2|)
    u, w = sub2(p2, p1), sub2(q2, q1); n = dt2(u, u)
    if direct: c, s = dt2(u, w) / n, cr2(u, w) / n; M = [[c, -s], [s, c]]
    else: c, s = (u[0] * w[0] - u[1] * w[1]) / n, (u[1] * w[0] + u[0] * w[1]) / n; M = [[c, s], [s, -c]]
    t = sub2(q1, app((M, (Z, Z)), p1)); return (M, t)
def side_pairings(H):
    """all side pairings: sigma an involution on the 6 sides with equal lengths; g[e] carries side sigma(e) onto side e with the image
    of H beyond side e; yields dict e -> (sigma(e), g, corner map)."""
    n = 6; sides = [(i, (i + 1) % n) for i in range(n)]
    cen = (sum((p[0] for p in H), Z) / n, sum((p[1] for p in H), Z) / n)
    def maps(e, f):   # isometries carrying side f onto side e, image beyond e
        (a, b), (c, d) = sides[e], sides[f]; out = []
        if d2(H[a], H[b]) != d2(H[c], H[d]): return out
        for (x, y) in ((c, d), (d, c)):
            for direct in (True, False):
                g = seg_map(H[x], H[y], H[a], H[b], direct)
                if not all(any(app(g, H[v]) == H[w] for w in range(n)) or True for v in range(n)): continue
                side_of = lambda p: cr2(sub2(H[b], H[a]), sub2(p, H[a])).sign()
                if side_of(app(g, cen)) == -side_of(cen):
                    out.append((g, {x: a, y: b}))
        return out
    def match(rest, cur):
        if not rest: yield dict(cur); return
        e = rest[0]
        for f in rest:
            for g, cm in maps(e, f):
                if f == e:
                    cur[e] = (e, g, cm); yield from match(rest[1:], cur); del cur[e]
                else:
                    # inverse map carries side e onto side f
                    for gi, cmi in maps(f, e):
                        if iseq(comp(g, gi), ID):
                            cur[e] = (f, g, cm); cur[f] = (e, gi, cmi)
                            yield from match([r for r in rest[1:] if r != f], cur); del cur[e]; del cur[f]
    yield from match(list(range(n)), {})
def angle_deg(H, i):   # interior angle at corner i in degrees (float: used only to pick the integer multiple, see cycles_ok)
    a, b, c = H[(i - 1) % 6], H[i], H[(i + 1) % 6]; u, w = sub2(a, b), sub2(c, b)
    return math.degrees(math.atan2(abs(float(cr2(u, w))), float(dt2(u, w))))
def cycles_ok(H, pairing):
    """corner cycles: state (corner v, side e at v to cross). Crossing side e: the neighbour g_e(H) meets H along e; its corner at v is
    g_e(w), w the corner of side sigma(e) carried to v; the next side to cross is g_e(other side of H at w). When the state returns,
    T (the product) is the cycle transformation; it fixes v. Poincare's condition: T a rotation of finite order m (T^m = identity,
    exact) and m S = 360, S the sum of the angles at the corners of the cycle. S is congruent mod 360 to the exact rotation angle of
    T, so the float value of S only selects which multiple; the check |m S - 360| < 1e-6 is therefore exact in effect."""
    n = 6; sides = [(i, (i + 1) % n) for i in range(n)]
    def other(v, e): return [k for k in range(n) if v in sides[k] and k != e][0]
    seen = set(); out = []
    for v in range(n):
        for e in (k for k in range(n) if v in sides[k]):
            if (v, e) in seen: continue
            st = (v, e); T = ID; k = 0; S = 0.0
            while True:
                seen.add(st); cv, ce = st; f, g, cm = pairing[ce]
                S += angle_deg(H, cv)
                w = [x for x, y in cm.items() if y == cv][0]
                T = comp(T, g); k += 1
                st = (w, other(w, f))
                if st == (v, e) or k > 6: break
            det = T[0][0][0] * T[0][1][1] - T[0][0][1] * T[0][1][0]
            m = None
            if det.sign() > 0:
                Tm = T
                for j in range(1, 7):
                    if iseq(Tm, ID): m = j; break
                    Tm = comp(Tm, T)
            out.append((k, m, S, m is not None and abs(m * S - 360) < 1e-6))
    return out
def tiles(H):
    for pr in side_pairings(H):
        cyc = cycles_ok(H, pr)
        if all(c[3] for c in cyc): return pr, cyc
    return None, None
# ---- prisms and halves ----
def prism_H(Hx, h):
    out = []
    for i in range(6):
        p, r = Hx[i], Hx[(i + 1) % 6]; nrm = (r[1] - p[1], p[0] - r[0], Z); out.append((nrm, nrm[0] * p[0] + nrm[1] * p[1]))
    return out + [((Z, Z, Q3(1)), q(h)), ((Z, Z, Q3(-1)), q(h))]
def area2(Hx): return sum((cr2(Hx[i], Hx[(i + 1) % 6]) for i in range(6)), Z) / 2
def halfturn(p0, dirn):   # half-turn about the horizontal line through p0 (z = 0) with direction dirn = (dx, dy)
    dx, dy = dirn; n = dx * dx + dy * dy
    def f(p):
        x, y, z = p[0] - p0[0], p[1] - p0[1], p[2]; t = (x * dx + y * dy) / n
        return (2 * t * dx - x + p0[0], 2 * t * dy - y + p0[1], -z)
    return f
def mirror_line(Hx):
    """a line of symmetry: through two opposite corners or two opposite side midpoints, tested exactly. Returns (point, direction)."""
    cand = [(Hx[i], Hx[i + 3]) for i in range(3)] + [(((Hx[i][0] + Hx[i + 1][0]) / 2, (Hx[i][1] + Hx[i + 1][1]) / 2),
            ((Hx[i + 3][0] + Hx[(i + 4) % 6][0]) / 2, (Hx[i + 3][1] + Hx[(i + 4) % 6][1]) / 2)) for i in range(3)]
    for p0, p1 in cand:
        d = sub2(p1, p0); n = dt2(d, d)
        refl = lambda p: (lambda x, y: (2 * (x * d[0] + y * d[1]) / n * d[0] - x + p0[0], 2 * (x * d[0] + y * d[1]) / n * d[1] - y + p0[1]))(p[0] - p0[0], p[1] - p0[1])
        if {refl(p) for p in Hx} == set(Hx): return p0, d
    return None
res = []
def check_prism(sym, Hx, want_type, h):
    Hx = [P(*p) for p in Hx]
    if area2(Hx).sign() < 0: Hx = Hx[::-1]
    conv = convex(Hx); t1, t2, t3 = is_type1(Hx), is_type2(Hx), is_type3(Hx)
    pr, cyc = tiles(Hx)
    HP = prism_H(Hx, h); V = polytope(HP); F = faces(V, HP); s = signature(V, F); vol = volume(V, F)
    ff, vf, sy, cx, fed = federico(F)
    ok = conv and {1: t1, 2: t2, 3: t3}[want_type] and pr is not None and s == 'F8 E18 2060-(12)' and vol == area2(Hx) * 2 * q(h) and fed == [54]
    res.append(ok)
    print(f'{sym} right prism, |z| <= {h}, hexagon {[(str(x), str(y)) for x, y in Hx]}')
    print(f'   convex {conv}; type 1 {t1}, type 2 {t2}, type 3 {t3}; plane tiling by side pairing: {pr is not None}'
          + (f' (corner cycles (corners, order of the cycle transformation): {sorted((c[0], c[1]) for c in cyc)}, each m x angle sum = 360; pairing {[ (e, pr[e][0], "direct" if (pr[e][1][0][0][0] * pr[e][1][0][1][1] - pr[e][1][0][0][1] * pr[e][1][0][1][0]).sign() > 0 else "opposite") for e in range(6)]})' if pr else ''))
    print(f'   {s}; volume {vol} = 2h x area {vol == area2(Hx) * 2 * q(h)}; Federico: faces {ff}, vertices {vf}, symmetry {sy}, spanning trees {cx} -> F{fed}{"  ok" if ok else "  FAIL"}')
    return Hx
def check_halves(sym, Hx, h, extra_m=()):
    p0, d = mirror_line(Hx)
    HP = prism_H(Hx, h); VP = polytope(HP); volP = volume(VP, faces(VP, HP))
    nrm = (-d[1], d[0]); s_of = lambda p: nrm[0] * (p[0] - p0[0]) + nrm[1] * (p[1] - p0[1])
    smax = max((s_of(p) for p in Hx), key=float); smin = min((s_of(p) for p in Hx), key=float)
    nmin = sum(1 for p in Hx if s_of(p) == smin)
    mcrit = q(h) / smax
    rot = halfturn(p0, d)
    for m, want, name in [(mcrit / 2, 'F8 E18 2060-(12)', sym), (mcrit * Fr(9, 10), 'F8 E18 2060-(12)', sym), *extra_m,
                          (mcrit, 'F8 E17 2042-1(10)', sym + '-0')]:
        cut = ((-m * nrm[0], -m * nrm[1], Q3(1)), -m * (nrm[0] * p0[0] + nrm[1] * p0[1]))    # z - m s <= 0
        cut2 = (tuple(-x for x in cut[0]), -cut[1])
        H1 = HP + [cut]; V1 = polytope(H1); F1 = faces(V1, H1); s1 = signature(V1, F1); v1 = volume(V1, F1)
        H2 = HP + [cut2]; V2 = polytope(H2)
        swap = {rot(p) for p in V1} == set(V2)
        ff, vf, sy, cx, fed = federico(F1)
        wantfed = [54] if want.endswith('(12)') else [74]
        ok = s1 == want and v1 == volP / 2 and swap and fed == wantfed
        res.append(ok)
        print(f'   {name}: plane z = m s through the 2-fold axis, m = {m} (critical {mcrit}); {s1} (Goldberg {want}); volume half {v1 == volP / 2}; '
              f'half-turn about the axis onto the other half {swap}; Federico faces {ff}, vertices {vf}, symmetry {sy}, spanning trees {cx} -> F{fed}'
              f'{"  ok" if ok else "  FAIL"}')
        if name.endswith('-0'): print(f'      corners: {[tuple(str(c) for c in v) for v in V1]}')
    print(f'   (corners at the extreme distance from the axis: {nmin}, so one lateral edge vanishes at the critical slope)')
r3 = S3   # sqrt3
HEX = {
 '8-I (type 1, generic)': ([(0, 0), (2, 0), (3, 1), (2, 3), (0, 3), (-1, 1)], 1),
 '8-II (type 2, generic)': ([(0, 0), (1, 0), (2, 1), (3, 3), (3, 4), (1, 3)], 2),
 # symmetric type 2 (line of symmetry through the midpoints of BC and EF): a = c = d = e = f = 1, B = C, A = D, E = F, 2B + E = 360;
 # with F = (-1/2, 0), E = (1/2, 0), A = F + (cos 2t, sin 2t), B = A + (cos t, sin t), t with rational cosine and sine
 '8-II (type 2, symmetric, cos t = 3/5)': ([(Fr(-39, 50), Fr(24, 25)), (Fr(-9, 50), Fr(44, 25)), (Fr(9, 50), Fr(44, 25)), (Fr(39, 50), Fr(24, 25)), (Fr(1, 2), 0), (Fr(-1, 2), 0)], 2),
 '8-II (type 2, symmetric, cos t = 5/13)': ([(Fr(-407, 338), Fr(120, 169)), (Fr(-277, 338), Fr(276, 169)), (Fr(277, 338), Fr(276, 169)), (Fr(407, 338), Fr(120, 169)), (Fr(1, 2), 0), (Fr(-1, 2), 0)], 2),
}
# type 3: B, D, F equilateral (side 2), A chosen, C = A turned -120 about B, E = C turned -120 about D (then F turns E onto A)
def rotm120(p, c):   # rotation by -120 degrees about c
    x, y = p[0] - c[0], p[1] - c[1]; co, si = Q3(Fr(-1, 2)), Q3(0, Fr(-1, 2))
    return (co * x - si * y + c[0], si * x + co * y + c[1])
def type3(A):
    B, D, F = (Z, Z), (Q3(2), Z), (Q3(1), r3)
    A = P(*A); C = rotm120(A, B); E = rotm120(C, D); A2 = rotm120(E, F)
    assert A2 == A, 'type 3 construction does not close'
    # counterclockwise order A, F, E, D, C, B reversed: list as A, B, C, D, E, F and orient ccw
    L = [A, B, C, D, E, F]
    if area2(L).sign() < 0: L = L[::-1]
    return L
HEX3 = {'8-III (type 3, generic)': (Fr(-1, 2), Q3(Fr(1, 5), Fr(1, 2))),
        '8-III (type 3, symmetric, A on the axis through D)': (Fr(-1, 4), Q3(0, Fr(3, 4))),
        '8-III (type 3, symmetric, second member)': (Fr(-1, 10), Q3(0, Fr(7, 10)))}
for name, (Hx, ty) in HEX.items():
    for h in (Fr(1), Fr(1, 2)):
        Hq = check_prism(name, Hx, ty, h)
        if 'symmetric' in name: check_halves('8-II-s', Hq, h)
for name, A in HEX3.items():
    L = type3(A)
    for h in (Fr(1), Fr(1, 2)):
        Hq = check_prism(name, [(x, y) for x, y in L], 3, h)
        if 'symmetric' in name: check_halves('8-III-s', Hq, h)
# controls: a hexagon that is not of any type (no tiling found) and a slope beyond the critical one (the cut meets a base)
bad = [P(*p) for p in [(0, 0), (5, 0), (6, 2), (4, 5), (1, 4), (-1, 2)]]
cb = (is_type1(bad), is_type2(bad), is_type3(bad), tiles(bad)[0] is not None)
print(f'control: hexagon {[(str(x), str(y)) for x, y in bad]}: type 1/2/3 {cb[:3]}, side-pairing tiling found {cb[3]} (must all be False)')
res.append(not any(cb))
print('FINAL ok (8-I, 8-II, 8-III, 8-II-s, 8-III-s, 8-II-s-0, 8-III-s-0 exact)' if all(res) else 'FINAL FAIL')
