"""Division completeness (Fable area 1, 29 Dec 2026): the families of convex cones that occur as a part-cone of a division of a
parent with symmetry group G (the full cube group Oh for the truncated octahedron, Td for 16-I) into congruent convex parts permuted
transitively by a subgroup K of G. Theory (README, 'Division completeness'): such a division is the parent cut by the K-images of
one convex cone C at the centre, and C is (H) a half-space, (L) a wedge (lune), (F) a member of a family with one free corner
orbit, or (D) a cone whose corner rays are rotation axes of K (finite list, found by exhaustive search in dc_classify.py).
Every family here is verified by the exact tiling test at sample members (dc_classify.py). With Claude (Anthropic)."""
from dc_lib import *

def refl(nu):
    nn = dot(nu, nu)
    return lambda p: tuple(p[k] - 2 * dot(p, nu) * nu[k] / Fr(nn) for k in range(3))
def gmap(g): return lambda p: act(g, p)
def comp(f, h): return lambda p: f(h(p))
def find(G, pred): return next(g for g in sorted(G) if pred(g))
def order(g):
    k, x = 1, g
    while x != ID: x = mul(x, g); k += 1
    return k
def axis_of(g):
    """line (primitive, up to sign) fixed by the rotation g or by -g"""
    s = gdet(g); M = [[(s * g[1][i] if g[0][i] == j else 0) - (1 if i == j else 0) for j in range(3)] for i in range(3)]
    for a, b in itertools.combinations(M, 2):
        v = cross(a, b)
        if any(v): return pline(v)
    return None
def rot_axes(G):
    """axis points (both ends) of the rotations of G, with the order of the rotation subgroup fixing them"""
    A = {}
    for g in G:
        if gdet(g) == 1 and g != ID:
            a = axis_of(g)
            for e in (a, tuple(-x for x in a)): A[e] = max(A.get(e, 1), order(g))
    return A
def induced_order(g, a):
    """order of the action of g on the plane a^perp (g maps the line a to itself)"""
    d = [v for v in ((a[1], -a[0], 0), (0, a[2], -a[1]), (a[2], 0, -a[0])) if any(v)][:2]; k, x = 1, g
    while any(act(x, v) != v for v in d): x = mul(x, g); k += 1
    return k
def perp(a):
    d0 = next(v for v in ((a[1], -a[0], 0), (0, a[2], -a[1]), (a[2], 0, -a[0])) if any(v)); return d0, cross(a, d0)
def canon(vecs, G): return min(tuple(sorted(prim(act(g, v)) for v in vecs)) for g in G)

def families(G):
    """list of dicts: name, k (number of parts), kind 'pt' | 'arc' | 'tri', dom (parameter corners), and either
    corners = list of ('fix', vector) | ('lin', map) in cyclic order, or normals = list of ('fix', v) | ('lin', map), axis maps"""
    Fm = []; minus1 = ((0, 1, 2), (-1, -1, -1)) in G
    A = rot_axes(G); two = sorted({pline(a) for a, o in A.items() if o in (2, 4)})
    idm = lambda p: p
    # ---- (H) halves: normals n with -n in the G-orbit of n
    if minus1:
        Fm.append(dict(name='H half-space, any central plane', k=2, kind='tri', dom=[(0, 0, 1), (1, 1, 1), (0, 1, 1)], normals=[('lin', idm)]))
    else:
        for cl in sorted({canon([a], G) for a in two}):
            a = cl[0]; d0, d1 = perp(a)
            for u, w in ((d0, d1), (d1, tuple(-x for x in d0))):
                Fm.append(dict(name=f'H half-space, plane through the 2-fold axis {a}', k=2, kind='arc', dom=[u, w], normals=[('lin', idm)]))
        for g in sorted(G):
            if gdet(g) == -1:
                a = axis_of(g)
                if act(g, a) == tuple(-x for x in a): Fm.append(dict(name=f'H half-space, normal {a} reversed by a symmetry', k=2, kind='pt', dom=[a], normals=[('fix', a)]))
    # ---- (L-A) wedges about an axis a turned by a symmetry acting on a^perp as a rotation of order k >= 3
    seen = set()
    for g in sorted(G):
        a = axis_of(g)
        if a is None or act(g, a) not in (a, tuple(-x for x in a)): continue
        k = induced_order(g, a)
        if k < 3: continue
        key = (canon([a], G), k)
        if key in seen: continue
        seen.add(key); d0, _ = perp(a); gm = gmap(g)
        Fm.append(dict(name=f'L-A {k} wedges about {a}, any turn', k=k, kind='arc', dom=[d0, act(g, d0)], axis=a,
                       normals=[('lin', lambda d, a=a: cross(a, d)), ('lin', lambda d, a=a, gm=gm: cross(gm(d), a))], inside=lambda d, gm=gm: tuple(x + y for x, y in zip(d, gm(d)))))
    # ---- (L-BC) quarter wedges {n.x >= 0, m.x >= 0}: n a 2-fold rotation axis reversed by some symmetry, m any vector normal to n
    for cl in sorted({canon([a], G) for a in two}):
        n = cl[0]
        if not any(act(h, n) == tuple(-x for x in n) for h in G): continue
        d0, d1 = perp(n)
        for u, w in ((d0, d1), (d1, tuple(-x for x in d0))):
            Fm.append(dict(name=f'L-C quarter: half n = {n} (2-fold axis), halved by any plane through the axis', k=4, kind='arc', dom=[u, w],
                           normals=[('fix', n), ('lin', idm)], rays=[('lin', lambda m, n=n: cross(n, m))]))
    # ---- (F1) rotation groups with three axis classes: tripod families over each Coxeter triangle
    subs = subgroups(G)
    for K, _ in classes(subs, G):
        if any(gdet(g) < 0 for g in K): continue
        AK = rot_axes(K); pts = sorted(AK); orb = {}
        for a in pts: orb.setdefault(min(act(g, a) for g in K), []).append(a)
        if len(orb) != 3: continue
        c1, c2, c3 = list(orb.values()); tri = set()
        for a in c1:
            for b in c2:
                for c in c3:
                    o = det3(a, b, c)                         # both orientations: mirror-image triangles need not be equivalent under G
                    if o == 0: continue
                    N = [tuple(o * x for x in n) for n in (cross(a, b), cross(b, c), cross(c, a))]
                    if any(all(dot(n, x) >= 0 for n in N) for x in pts if x not in (a, b, c)): continue
                    tri.add((a, b, c))
        reps = {}
        for (a, b, c) in sorted(tri):
            # Coxeter check: angles pi/l, pi/m, pi/n at corners of orders l, m, n
            def ang_ok(P, Q, R, o):
                n1, n2 = cross(P, Q), cross(R, P); d = -dot(n1, n2); q = dot(n1, n1) * dot(n2, n2)   # interior angle cosine = d / sqrt(q)
                return {2: d == 0, 3: d > 0 and 4 * d * d == q, 4: d > 0 and 2 * d * d == q}[o]
            def ang_le(P, Q, R, o):   # interior angle at P at most 2 pi / o (necessary: the tile's own angle there is 2 pi / o)
                n1, n2 = cross(P, Q), cross(R, P); d = -dot(n1, n2); q = dot(n1, n1) * dot(n2, n2)
                return {2: True, 3: d >= 0 or 4 * d * d <= q, 4: d >= 0}[o]
            if not (ang_le(a, b, c, AK[a]) and ang_le(b, c, a, AK[b]) and ang_le(c, a, b, AK[c])): continue
            assert ang_ok(a, b, c, AK[a]) and ang_ok(b, c, a, AK[b]) and ang_ok(c, a, b, AK[c]), ('empty triangle that is not a Coxeter triangle', a, b, c)
            reps.setdefault(canon([a, b, c], G), (a, b, c))
        for (a, b, c) in reps.values():
            sab, sbc, sca = refl(cross(a, b)), refl(cross(b, c)), refl(cross(c, a))
            Fm.append(dict(name=f'F1 tripod, rotation group of order {len(K)} (axis orders {AK[a]},{AK[b]},{AK[c]}), triangle {a} {b} {c}', k=len(K), kind='tri', dom=[a, b, c], K=K,
                           corners=[('fix', a), ('lin', sab), ('fix', b), ('lin', sbc), ('fix', c), ('lin', sca)]))
    # ---- (F2), (F3): one free corner on a mirror; groups C4h, D2d, D3d, Th (those of them inside G)
    def add(name, k, gens, dom, corners, **kw):
        K = closure(gens)
        if K <= G:
            for j in range(0, len(dom), 2): Fm.append(dict(name=name + (f' [arc {j // 2 + 1}]' if len(dom) > 2 else ''), k=k, kind='arc', dom=dom[j:j + 2], corners=corners, K=K, **kw))
    P = lambda *p: tuple(p)
    def el(perm, sg): return (tuple(perm), tuple(sg))
    C4z = el((1, 0, 2), (-1, 1, 1)); mz = el((0, 1, 2), (1, 1, -1)); C2x = el((0, 1, 2), (1, -1, -1)); C2y = el((0, 1, 2), (-1, 1, -1)); C2z = el((0, 1, 2), (-1, -1, 1))
    mxy = el((1, 0, 2), (1, 1, 1)); mx = el((0, 1, 2), (-1, 1, 1)); my = el((0, 1, 2), (1, -1, 1)); inv = el((0, 1, 2), (-1, -1, -1))
    C3 = el((2, 0, 1), (1, 1, 1))                      # (x, y, z) -> (z, x, y)
    S4z = mul(C4z, mz); C2d = el((1, 0, 2), (1, 1, -1))   # half-turn about (1,1,0)
    assert act(C4z, (1, 0, 0)) == (0, 1, 0) and act(C3, (1, 0, 0)) == (0, 1, 0) and act(C2d, (1, 1, 0)) == (1, 1, 0) and gdet(C2d) == 1
    add('F2 C4h: eighths (N, p, C4 p), p on the mirror z = 0', 8, [C4z, mz], [P(1, 0, 0), P(0, 1, 0)],
        [('fix', P(0, 0, 1)), ('lin', idm), ('lin', gmap(C4z))], fixed_sides={1: P(0, 0, 1)})
    add('F2 D2d (mirrors x = +-y): eighths (N, p, C2x p), p on the mirror x = y', 8, [S4z, mxy], [P(1, 1, 0), P(0, 0, 1), P(1, 1, 0), P(0, 0, -1)],
        [('fix', P(0, 0, 1)), ('lin', idm), ('fix', P(1, 0, 0)), ('lin', gmap(C2x))], open_end=1)
    add('F2 D2d (mirrors x = 0, y = 0): eighths (N, p, C2 p), p on the mirror y = 0', 8, [S4z, mx], [P(1, 0, 0), P(0, 0, 1), P(1, 0, 0), P(0, 0, -1)],
        [('fix', P(0, 0, 1)), ('lin', idm), ('fix', P(1, 1, 0)), ('lin', gmap(C2d))], open_end=1)
    C2c = lambda c: (lambda p: tuple(2 * dot(p, c) * c[k] / Fr(dot(c, c)) - p[k] for k in range(3)))
    add('F2 D3d: twelfths (N, p, C2 p), p on a mirror through the 3-fold axis', 12, [C3, mxy, inv], [P(1, 1, -2), P(1, 1, 1), P(1, 1, -2), P(-1, -1, -1)],
        [('fix', P(1, 1, 1)), ('lin', idm), ('fix', P(1, 0, -1)), ('lin', C2c(P(1, 0, -1)))], open_end=1)
    add('F2 Th: twenty-fourths (c, p, e_y, C3 p), p on the mirror z = 0', 24, [C3, mz, C2z], [P(1, 0, 0), P(0, 1, 0)],
        [('fix', P(1, 1, 1)), ('lin', idm), ('fix', P(0, 1, 0)), ('lin', gmap(C3))])
    add('F3 D3d: sixths, kites (p, C2 p, S, C2\' p), p on a mirror', 6, [C3, mxy, inv], [P(1, 1, -2), P(1, 1, 1)],
        [('lin', idm), ('fix', P(1, 0, -1)), ('lin', C2c(P(1, 0, -1))), ('fix', P(-1, -1, -1)), ('lin', C2c(P(0, 1, -1))), ('fix', P(0, 1, -1))], open_end=1)
    add('F3 D3d: sixths, kites, p on the opposite half of a mirror', 6, [C3, mxy, inv], [P(-1, -1, 2), P(1, 1, 1)],
        [('lin', idm), ('fix', P(-1, 0, 1)), ('lin', C2c(P(-1, 0, 1))), ('fix', P(-1, -1, -1)), ('lin', C2c(P(0, -1, 1))), ('fix', P(0, -1, 1))], open_end=1)
    add('F3 Th: twelfths, pyritohedral pentagons (p, c, C3 p, m C3 p, c\'), p on the mirror z = 0', 12, [C3, mz, C2z], [P(1, 0, 0), P(1, 1, 0)],
        [('lin', idm), ('fix', P(1, 1, 1)), ('lin', gmap(C3)), ('fix', P(0, 1, 0)), ('lin', comp(gmap(mz), gmap(C3))), ('fix', P(1, 1, -1))])
    add('F3 D2d (mirrors x = +-y): quarters (p, C2x p, C2y p), p on the mirror x = y (inside F1 S4)', 4, [S4z, mxy], [P(1, 1, 0), P(0, 0, 1)],
        [('lin', idm), ('fix', P(1, 0, 0)), ('lin', gmap(C2x)), ('fix', P(0, 0, -1)), ('lin', gmap(C2y)), ('fix', P(0, 1, 0))], open_end=1)
    add('F3 D2d (mirrors x = 0, y = 0): quarters, p on the mirror y = 0 (inside F1 S4)', 4, [S4z, mx], [P(1, 0, 0), P(0, 0, 1)],
        [('lin', idm), ('fix', P(1, 1, 0)), ('lin', gmap(C2d)), ('fix', P(0, 0, -1)), ('lin', gmap(mul(C2z, C2d))), ('fix', P(1, -1, 0))], open_end=1)
    # ---- (F1q) S4 and S6: loop and tail; two-parameter, quadratic walls
    if S4z in G:
        Fm.append(dict(name='F1 S4: quarters, triangles (p, s p, s^2 p), s the rotary reflection of 90 deg about z, p = (x, y, 1)', k=4, kind='quad', K=closure([S4z]),
                       N=P(0, 0, 1), e1=P(1, 0, 0), e2=P(0, 1, 0), cornermaps=[idm, gmap(S4z), gmap(mul(S4z, S4z))], sides=['q', 'q', 'l']))
    S6 = mul(C3, inv)
    if S6 in G:
        R = gmap(C3); R2 = gmap(mul(C3, C3)); neg = lambda p: tuple(-x for x in p)
        Fm.append(dict(name='F1 S6: sixths, kites (N, p, -R^2 p, R p), R the turn of 120 deg about (1,1,1), p = N + x(1,-1,0) + y(1,1,-2)', k=6, kind='quad', K=closure([S6]),
                       N=P(1, 1, 1), e1=P(1, -1, 0), e2=P(1, 1, -2), cornermaps=[lambda p: P(1, 1, 1), idm, comp(neg, R2), R], sides=['l', 'q', 'q', 'l']))
    return Fm

def cone_at(fam, p):
    """inward normals of the member of the family at parameter p (a vector); None if degenerate"""
    if 'normals' in fam:
        N = [v if t == 'fix' else f(p) for t, f, in [(t, x) for t, x in fam['normals']] for v in [f]] if False else [(x if t == 'fix' else x(p)) for t, x in fam['normals']]
        if 'inside' in fam:
            c = fam['inside'](p); N = [n if sgn(dot(n, c)) > 0 else tuple(-x for x in n) for n in N]
        if any(not any(sgn(x) != 0 for x in n) for n in N): return None
        if len(N) == 2 and not any(sgn(x) != 0 for x in cross(N[0], N[1])): return None
        return N
    Q = [(x if t == 'fix' else x(p)) for t, x in fam['corners']] if 'corners' in fam else [f(p) for f in fam['cornermaps']]
    # drop repeated consecutive rays
    q = []
    for v in Q:
        if q and not any(sgn(x) != 0 for x in cross(q[-1], v)) and sgn(dot(q[-1], v)) > 0: continue
        q.append(v)
    while len(q) > 1 and not any(sgn(x) != 0 for x in cross(q[-1], q[0])) and sgn(dot(q[-1], q[0])) > 0: q.pop()
    if len(q) < 3: return None
    try: N, _ = cone_normals(q)
    except ValueError: return None
    return N
def linear_forms(fam, V, E):
    """vectors l such that the combinatorial type of parent-and-cone can change only where some l.p = 0 (linear families)"""
    L = set(); B = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
    def add(f):
        l = tuple(Fr(f(b)) for b in B)
        t = (3, -5, 7); assert f(t) == dot(l, t), 'form not linear'
        if any(l): L.add(pline(l))
    if 'normals' in fam:
        for t, x in fam['normals']:
            if t == 'lin':
                for v in V: add(lambda p, x=x, v=v: dot(x(p), v))
        for t, x in fam.get('rays', []):
            for (v, w) in E: add(lambda p, x=x, v=v, w=w: det3(x(p), v, w))
        return sorted(L)
    C = fam['corners']; m = len(C)
    for i in range(m):
        (t1, a), (t2, b) = C[i], C[(i + 1) % m]
        if t1 == 'lin':
            for (v, w) in E: add(lambda p, a=a, v=v, w=w: det3(a(p), v, w))
        if t1 == 'fix' and t2 == 'fix': continue
        if t1 == 'lin' and t2 == 'lin':
            assert i in fam.get('fixed_sides', {}), 'side between two moving corners'; continue
        for v in V:
            if t1 == 'fix': add(lambda p, a=a, b=b, v=v: det3(a, b(p), v))
            else: add(lambda p, a=a, b=b, v=v: det3(a(p), b, v))
    return sorted(L)

def arc_samples(dom, L, open_end=None):
    u, w = dom; T = {Fr(0), Fr(1)}
    for l in L:
        a, b = dot(l, u), dot(l, w)
        if a != b:
            t = Fr(a) / (a - b)
            if 0 < t < 1: T.add(t)
    T = sorted(T); S = []
    for i, t in enumerate(T):
        S.append(t)
        if i + 1 < len(T): S.append((t + T[i + 1]) / 2)
    if open_end == 1: S = [t for t in S if t != 1]
    if open_end == 0: S = [t for t in S if t != 0]
    return [tuple((1 - t) * Fr(u[k]) + t * Fr(w[k]) for k in range(3)) for t in S]
def tri_samples(dom, L):
    """one point in every cell (of every dimension) of the arrangement of the great circles l.p = 0 inside the closed spherical polygon dom"""
    cells = [[prim(q) for q in dom]]
    for l in L:
        new = []
        for c in cells:
            s = [(dot(l, q) > 0) - (dot(l, q) < 0) for q in c]
            if all(x >= 0 for x in s) or all(x <= 0 for x in s): new.append(c); continue
            pos, neg = [], []; m = len(c)
            for i in range(m):
                a, b = c[i], c[(i + 1) % m]; sa, sb = s[i], s[(i + 1) % m]
                if sa >= 0: pos.append(a)
                if sa <= 0: neg.append(a)
                if sa * sb < 0:
                    da, db = dot(l, a), dot(l, b); x = prim(tuple(abs(db) * a[k] + abs(da) * b[k] for k in range(3))); pos.append(x); neg.append(x)
            new.append(pos); new.append(neg)
        cells = new
    S = set()
    for c in cells:
        S.add(prim(tuple(sum(q[k] for q in c) for k in range(3))))
        for i in range(len(c)):
            S.add(c[i]); S.add(prim(tuple(c[i][k] + c[(i + 1) % len(c)][k] for k in range(3))))
    return sorted(S), len(cells)
def samples(fam, V, E):
    if fam['kind'] == 'pt': return [fam['dom'][0]], 0
    L = linear_forms(fam, V, E)
    if fam['kind'] == 'arc': return arc_samples(fam['dom'], L, fam.get('open_end')), len(L)
    return tri_samples(fam['dom'], L)[0], len(L)
