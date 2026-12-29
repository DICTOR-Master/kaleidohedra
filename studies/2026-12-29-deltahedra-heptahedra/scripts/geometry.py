"""Exact geometry of the deltahedron builds: hull, symmetry group, centre, cones and piece shapes, Dehn invariants of the
solids and of the pieces, distances.  Run on the compute host:  python3 geometry.py  (writes ../results/geometry.json).
Study 2026-12-29-deltahedra-heptahedra (DICTO's question of 29 Dec 2026; with Claude, Anthropic).
Construction: #126 The DICTO Heptahedra (Theorems 7, 8; Proposition 4; Corollary 2)."""
import itertools, json, os, sys, time
from fractions import Fraction as Fr
import mpmath as mp
from field import Field, El, Cx, sub, add, dot, cross, smul, is_root_of_unity, unity_bound
import solids as S

T0 = time.time()
CHECKS = []


def check(name, ok, must=True):
    """must=True: the check has to pass; must=False: a control that has to FAIL (ok is the raw outcome)."""
    good = (ok == must)
    CHECKS.append((name, bool(ok), must, good))
    print(('ok   ' if good else 'FAIL ') + name + ('' if must else '  [control: fails as it must]' if good else '  [control did not fail]'), flush=True)
    return good


def hull(F, V):
    n = len(V)
    faces = {}
    for i, j, k in itertools.combinations(range(n), 3):
        nv = cross(sub(V[j], V[i]), sub(V[k], V[i]))
        if all(x.is_zero() for x in nv):
            continue
        sg = [dot(nv, sub(V[l], V[i])).sign() for l in range(n)]
        if any(s > 0 for s in sg) and any(s < 0 for s in sg):
            continue
        if any(s > 0 for s in sg):
            nv = smul(-1, nv)
        on = frozenset(l for l in range(n) if sg[l] == 0)
        if on not in faces:
            faces[on] = nv
    fl = sorted(faces, key=lambda f: sorted(f))
    edges = []
    for a, b in itertools.combinations(range(len(fl)), 2):
        c = fl[a] & fl[b]
        if len(c) == 2:
            edges.append((tuple(sorted(c)), a, b))
        assert len(c) <= 2
    used = set().union(*fl)
    return dict(faces=fl, normals=[faces[f] for f in fl], edges=edges, on_hull=len(used) == n)


def norm2(v):
    return dot(v, v)


def solid_Z(F, V, H, elen):
    """Z = exp(2 i S), S = sum of the dihedral angles over the edges (all edges of length elen).  Also the per-edge data."""
    L = elen * elen
    N = Cx(F.const(1), F.const(0))
    Dm = F.const(1)
    per = []
    for (p, q), a, b in H['edges']:
        pq = sub(V[p], V[q])
        assert norm2(pq) == L, 'edge length differs'
        n1, n2 = H['normals'][a], H['normals'][b]
        lam = dot(cross(n1, n2), pq) / L
        if lam.sign() < 0:
            lam = -lam
        w = Cx(-dot(n1, n2), lam * elen)
        m = norm2(n1) * norm2(n2)
        assert (w.re * w.re + w.im * w.im) == m
        N = N * (w * w)
        Dm = Dm * m
        per.append((p, q, w, m))
    return N.scale(Dm.inv()), per


def edge_classes_deltahedron(F, per, elen):
    L = elen * elen
    den = L * L * Fr(3, 4)
    cl = {}
    for p, q, w, m in per:
        assert den * den == m
        c = w.re / den
        cl.setdefault(c, []).append((p, q))
    out = []
    for c, es in cl.items():
        cv = c.num()
        out.append(dict(count=len(es), cos=repr(c), cos_decimal=mp.nstr(cv, 15), theta_deg=mp.nstr(mp.degrees(mp.acos(cv)), 12),
                        cos_minpoly=str(c.minpoly().as_expr())))
    out.sort(key=lambda d: float(d['theta_deg']))
    return out


def symmetry_group(F, V):
    n = len(V)
    D = [[norm2(sub(V[i], V[j])) for j in range(n)] for i in range(n)]
    perms = []

    def rec(p):
        i = len(p)
        if i == n:
            perms.append(tuple(p))
            return
        for c in range(n):
            if c in p:
                continue
            if all(D[i][j] == D[c][p[j]] for j in range(i)):
                p.append(c)
                rec(p)
                p.pop()
    rec([])
    # proper / improper: orientation of a fixed non-degenerate vertex frame
    fr = None
    for q in itertools.combinations(range(n), 4):
        d0 = dot(sub(V[q[1]], V[q[0]]), cross(sub(V[q[2]], V[q[0]]), sub(V[q[3]], V[q[0]])))
        if not d0.is_zero():
            fr = (q, d0.sign())
            break
    proper = []
    for g in perms:
        q = [g[x] for x in fr[0]]
        d1 = dot(sub(V[q[1]], V[q[0]]), cross(sub(V[q[2]], V[q[0]]), sub(V[q[3]], V[q[0]])))
        proper.append(d1.sign() == fr[1])
    return perms, proper


def orbits(items, perms, act):
    seen, out = set(), []
    for it in items:
        if it in seen:
            continue
        o = {act(g, it) for g in perms}
        seen |= o
        out.append(sorted(o, key=lambda f: sorted(f) if not isinstance(f, int) else f))
    return out


def piece_vertices(O, X, c):
    """Tetrahedron (O, X1, X2, X3) with the three outer corners cut: points O + sum s_i (X_i - O), s_i <= c, sum s <= 1.
    c = 2/3 is the DICTO heptahedron (cut at a third); c = 1 is the uncut tetrahedron."""
    d = [sub(x, O) for x in X]
    c = Fr(c)
    S3 = {(Fr(0), Fr(0), Fr(0))}
    for i in range(3):
        e = [Fr(0)] * 3
        e[i] = c
        S3.add(tuple(e))
    if c < 1:
        for i in range(3):
            for j in range(3):
                if i != j:
                    e = [Fr(0)] * 3
                    e[i], e[j] = c, 1 - c
                    S3.add(tuple(e))
    pts = []
    for s in sorted(S3):
        p = O
        for i in range(3):
            p = add(p, smul(s[i], d[i]))
        pts.append(p)
    return pts


def dehn_edge_classes(F, V):
    """Dehn invariant of the convex polytope with vertices V, written as sum over classes of (rational coefficient) * |e0| (x) theta0:
    edges are grouped by direction and by cos^2 of the dihedral angle; an edge e = rho * e0 with angle theta0 counts +rho, with
    angle pi - theta0 counts -rho (l (x) (pi - t) = - l (x) t); right angles count 0.  All class coefficients 0 => Dehn invariant 0."""
    H = hull(F, V)
    classes = []   # [e0 vector, cos2, coefficient, theta0 numeric]
    for (p, q), a, b in H['edges']:
        e = sub(V[p], V[q])
        n1, n2 = H['normals'][a], H['normals'][b]
        d12 = dot(n1, n2)
        if d12.is_zero():
            continue
        cos2 = d12 * d12 / (norm2(n1) * norm2(n2))
        sgn = (-d12).sign()        # sign of cos(theta)
        for cl in classes:
            if cl[1] == cos2 and all(x.is_zero() for x in cross(e, cl[0])):
                rho = dot(e, cl[0]) / norm2(cl[0])
                assert rho.is_rational()
                r = abs(rho.rational())
                cl[2] += sgn * r
                break
        else:
            th = mp.acos(mp.sqrt(cos2.num()))
            classes.append([e, cos2, Fr(sgn), th])
    fs = sorted(len(f) for f in H['faces'])
    return dict(faces=fs, n_vertices=len(V), n_edges=len(H['edges']), coefficients=[str(c[2]) for c in classes],
                theta0_deg=[mp.nstr(mp.degrees(c[3]), 10) for c in classes], all_zero=all(c[2] == 0 for c in classes))


O10 = [(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)]


def comps(d):
    return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]


def shell_corners_u(n):
    """Corners of whole shell n in one cone, as whole-number triples u: the point is O + sum (u_i / 3)(X_i - O).
    Build pieces at 2a + o (a1 + a2 + a3 = n), turned window pieces at 2m + (2,2,2) - o (m1 + m2 + m3 = n - 1); as #126 Theorem 7
    and scripts/whole_shells.py of the 21 Dec study."""
    P = set()
    for a in comps(n):
        for o in O10:
            P.add((2 * a[0] + o[0], 2 * a[1] + o[1], 2 * a[2] + o[2]))
    if n >= 1:
        for m in comps(n - 1):
            for o in O10:
                P.add((2 * m[0] + 2 - o[0], 2 * m[1] + 2 - o[1], 2 * m[2] + 2 - o[2]))
    return P


def analyse(make, nmax_dist=24):
    sd = make()
    F, V, elen, name = sd['F'], sd['V'], sd['elen'], sd['name']
    print('\n=== %s  (field degree %d: %s) ===' % (name, F.dim, ', '.join(F.names)), flush=True)
    R = dict(name=name, field_degree=F.dim, field_generators=F.names)
    check(name + ': coordinate field is a field', F.is_field())
    H = hull(F, V)
    nV, nE, nF = len(V), len(H['edges']), len(H['faces'])
    R.update(V=nV, E=nE, F=nF)
    check(name + ': convex, every vertex on the hull, Euler V - E + F = 2 (%d, %d, %d)' % (nV, nE, nF), H['on_hull'] and nV - nE + nF == 2)
    check(name + ': all faces triangles, all edges of one length (deltahedron)',
          all(len(f) == 3 for f in H['faces']) and all(norm2(sub(V[p], V[q])) == elen * elen for (p, q), _, _ in H['edges']))
    # centre
    O = tuple(sum((v[i] for v in V), F.const(0)) * Fr(1, nV) for i in range(3))
    perms, proper = symmetry_group(F, V)
    R['symmetry_order'] = len(perms)
    R['rotations'] = sum(proper)
    vorb = orbits(list(range(nV)), perms, lambda g, i: g[i])
    fixed_unique = True
    for ob in vorb:
        cen = tuple(sum((V[i][k] for i in ob), F.const(0)) * Fr(1, len(ob)) for k in range(3))
        fixed_unique &= all((cen[k] - O[k]).is_zero() for k in range(3))
    check(name + ': symmetry group of order %d (%d rotations) fixes exactly one point, the centre O = centroid of the vertices' % (len(perms), sum(proper)), fixed_unique)
    R['vertex_orbits'] = [len(o) for o in vorb]
    check(name + ': O strictly inside (on the inner side of every face plane)',
          all(dot(H['normals'][i], sub(O, V[min(f)])).sign() < 0 for i, f in enumerate(H['faces'])))
    Vset = {tuple(v) for v in V}
    R['centrally_symmetric'] = all(tuple(O[k] * 2 - v[k] for k in range(3)) in Vset for v in V)
    dO = [norm2(sub(v, O)) for v in V]
    R['centre_vertex_dist2_over_edge2'] = sorted({mp.nstr((d / (elen * elen)).num(), 15) for d in dO})
    R['circumscribed_sphere'] = len(set(dO)) == 1
    # faces: orbits and cone shapes
    forb = orbits(list(H['faces']), perms, lambda g, f: frozenset(g[i] for i in f))
    R['face_orbits'] = [len(o) for o in forb]
    shapes = {}
    for f in H['faces']:
        idx = sorted(f, key=lambda i: (dO[i].num(), i))
        ds = tuple(dO[i] for i in idx)
        if len(set(ds)) == 3:
            hand = dot(sub(V[idx[0]], O), cross(sub(V[idx[1]], O), sub(V[idx[2]], O))).sign()
        else:
            hand = 0
        shapes.setdefault((ds, hand), []).append(f)
    R['shapes'] = []
    for (ds, hand), fs in shapes.items():
        R['shapes'].append(dict(faces=len(fs), mirror_plane=(hand == 0), hand=hand,
                                centre_corner_dist2_over_edge2=[mp.nstr((d / (elen * elen)).num(), 15) for d in ds],
                                equal_distances=3 - len(set(ds)) + (1 if len(set(ds)) < 3 else 0)))
    R['n_shapes'] = len(shapes)
    R['faces'] = [sorted(f) for f in H['faces']]
    shape_of = {f: i for i, fs in enumerate(shapes.values()) for f in fs}
    R['face_shape'] = [shape_of[f] for f in H['faces']]
    # independent recount of the corners in real exact coordinates (points O + sum (u_i/3)(X_i - O) as triples of field elements)
    rc_shell, rc_cum, allp = [], [], set()
    for n in range(0, 9):
        U = shell_corners_u(n)
        pts = set()
        for f in H['faces']:
            idx = sorted(f)
            d = [sub(V[i], O) for i in idx]
            for u in U:
                pts.add(tuple(O[k] + d[0][k] * Fr(u[0], 3) + d[1][k] * Fr(u[1], 3) + d[2][k] * Fr(u[2], 3) for k in range(3)))
        allp |= pts
        rc_shell.append(len(pts))
        rc_cum.append(len(allp))
    R['recount_corners_per_whole_shell'] = rc_shell
    R['recount_corners_cumulative'] = rc_cum
    print('   corners (exact coordinates), whole shells 0..8: %s; filled build depth 0..8: %s' % (rc_shell, rc_cum), flush=True)
    R['all_pieces_have_mirror_plane'] = all(h == 0 for (_, h) in shapes)
    print('   faces %d in %d orbits %s; piece shapes %d: %s' % (nF, len(forb), R['face_orbits'], len(shapes),
          '; '.join('%d faces, dist^2/edge^2 %s, %s' % (s['faces'], s['centre_corner_dist2_over_edge2'], 'mirror plane' if s['mirror_plane'] else 'handed') for s in R['shapes'])), flush=True)
    # any centre: can ONE cone shape (mirror images allowed) serve?  necessary: a colouring of the vertices by distance with the
    # same multiset on every face.
    col2 = 0
    for bits in range(1, 2 ** nV - 1):
        if all(sum((bits >> i) & 1 for i in f) == 1 for f in H['faces']):
            col2 += 1
    col3 = 0
    fl = [tuple(f) for f in H['faces']]
    for colr in itertools.product(range(3), repeat=nV - 1):
        colr = (0,) + colr
        if all(len({colr[i] for i in f}) == 3 for f in fl):
            col3 += 1
    R['one_shape_colourings'] = dict(all_equal=R['circumscribed_sphere'], one_odd_corner_per_face=col2, three_distinct_per_face=col3)
    R['one_shape_possible_for_some_centre'] = bool(R['circumscribed_sphere'] or col2 or col3)
    # Dehn invariant of the solid
    Z, per = solid_Z(F, V, H, elen)
    R['dihedral_classes'] = edge_classes_deltahedron(F, per, elen)
    S_deg = sum(c['count'] * mp.mpf(c['theta_deg']) for c in R['dihedral_classes'])
    R['S_sum_of_dihedral_angles_deg'] = mp.nstr(S_deg, 12)
    k = is_root_of_unity(Z, F)
    R['Z_root_of_unity_order'] = k
    R['unity_bound'] = unity_bound(2 * F.dim)
    R['dehn_zero'] = bool(k)
    mpz = (Z.re * 2).minpoly()
    R['minpoly_2cos2S'] = str(mpz.as_expr())
    R['minpoly_2cos2S_leading'] = int(mpz.LC())
    R['Z_numeric_check'] = mp.nstr(abs(mp.e ** (2j * mp.radians(S_deg)) - mp.mpc(Z.re.num(), Z.im.num())), 5)
    print('   dihedral classes: ' + '; '.join('%d x %s deg (cos = %s)' % (c['count'], c['theta_deg'], c['cos']) for c in R['dihedral_classes']), flush=True)
    print('   S = %s deg; exp(2iS) root of unity: %s (tested powers 1..%d); minimal polynomial of 2cos(2S): %s' % (R['S_sum_of_dihedral_angles_deg'], 'order %d' % k if k else 'NO', R['unity_bound'], R['minpoly_2cos2S']), flush=True)
    check(name + ': Dehn invariant NOT zero (exp(2iS) is not a root of unity)', not k)
    check(name + ': 2cos(2S) is not an algebraic integer (leading coefficient %d): second proof' % R['minpoly_2cos2S_leading'], abs(R['minpoly_2cos2S_leading']) != 1)
    # relation to alpha = arccos(1/3) where sqrt2 is in the field
    r2 = None
    if 'r2' in F.names:
        r2 = F.gen(F.names.index('r2'))
    elif F.names == ['g']:
        r2 = F.gen(0) * F.gen(0)
    if r2 is not None:
        a1 = Cx(F.const(Fr(1, 3)), r2 * Fr(2, 3))
        A = a1 * a1
        Ai = A.conj()
        found = None
        for kk in range(0, 31):
            for sg in (1, -1):
                W = Z
                for _ in range(kk):
                    W = W * (Ai if sg == 1 else A)
                if is_root_of_unity(W, F):
                    found = sg * kk
                    break
            if found is not None:
                break
        R['S_as_multiple_of_alpha_mod_piQ'] = found
        print('   S = %s * arccos(1/3) modulo rational multiples of pi' % (found if found is not None else 'no whole multiple with |k| <= 30 of'), flush=True)
    # pieces: Dehn invariant by edge classes; controls
    R['pieces'] = []
    for (ds, hand), fs in shapes.items():
        f = fs[0]
        X = [V[i] for i in sorted(f)]
        hp = dehn_edge_classes(F, piece_vertices(O, X, Fr(2, 3)))
        c14 = dehn_edge_classes(F, piece_vertices(O, X, Fr(3, 4)))
        unc = dehn_edge_classes(F, piece_vertices(O, X, 1))
        R['pieces'].append(dict(faces_of_solid=len(fs), heptahedron=hp, control_cut_quarter=c14, control_uncut=unc))
        check(name + ': piece (%d faces): 7 faces (3 triangles, 3 pentagons, 1 hexagon), 10 corners, 15 edges' % len(fs),
              hp['faces'] == [3, 3, 3, 5, 5, 5, 6] and hp['n_vertices'] == 10 and hp['n_edges'] == 15)
        check(name + ': piece (%d faces): Dehn invariant 0, every edge-class coefficient 0 (%d classes)' % (len(fs), len(hp['coefficients'])), hp['all_zero'])
        check(name + ': control, corners cut at a quarter: coefficients all 0 (%s)' % ', '.join(c14['coefficients']), c14['all_zero'], must=False)
        check(name + ': control, uncut tetrahedron: coefficients all 0 (%s)' % ', '.join(unc['coefficients']), unc['all_zero'], must=False)
    # distinct distances from O among the corners of whole shell n
    grams = {}
    for f in H['faces']:
        idx = sorted(f)
        d = [sub(V[i], O) for i in idx]
        best = None
        for pm in itertools.permutations(range(3)):
            G = tuple(dot(d[pm[i]], d[pm[j]]) for i in range(3) for j in range(i, 3))
            key = tuple(repr(g) for g in G)
            if best is None or key < best[0]:
                best = (key, G)
        grams[best[0]] = best[1]
    dist = []
    for n in range(nmax_dist + 1):
        vals = set()
        U = shell_corners_u(n)
        for G in grams.values():
            g11, g12, g13, g22, g23, g33 = G
            for u in U:
                vals.add(g11 * (u[0] * u[0]) + g22 * (u[1] * u[1]) + g33 * (u[2] * u[2]) + g12 * (2 * u[0] * u[1]) + g13 * (2 * u[0] * u[2]) + g23 * (2 * u[1] * u[2]))
        dist.append(len(vals))
    R['distinct_distances_per_whole_shell'] = dist
    R['gram_classes'] = len(grams)
    print('   distinct distances from O, whole shells 0..%d: %s' % (nmax_dist, dist), flush=True)
    return R, dict(F=F, Z=Z)


def main():
    out = {}
    keep = {}
    for mk in S.DELTAHEDRA:
        R, K = analyse(mk)
        out[R['name']] = R
        keep[R['name']] = K
    print('\n=== expected structure ===')
    exp = {'tetrahedron': (4, 6, 4, 24, 1), 'triangular bipyramid (J12)': (5, 9, 6, 12, 1), 'octahedron': (6, 12, 8, 48, 1),
           'pentagonal bipyramid (J13)': (7, 15, 10, 20, 1), 'snub disphenoid (J84)': (8, 18, 12, 8, 2),
           'triaugmented triangular prism (J51)': (9, 21, 14, 12, 2), 'gyroelongated square bipyramid (J17)': (10, 24, 16, 16, 2),
           'icosahedron': (12, 30, 20, 120, 1)}
    for nm, (v, e, f, g, sh) in exp.items():
        R = out[nm]
        check(nm + ': V, E, F, symmetry order = %d, %d, %d, %d (Td, D3h, Oh, D5h, D2d, D3h, D4d, Ih)' % (v, e, f, g), (R['V'], R['E'], R['F'], R['symmetry_order']) == (v, e, f, g))
        check(nm + ': %d piece shape(s), every piece with a mirror plane' % sh, R['n_shapes'] == sh and R['all_pieces_have_mirror_plane'])
    for nm in ('tetrahedron', 'octahedron', 'icosahedron', 'triangular bipyramid (J12)', 'pentagonal bipyramid (J13)'):
        check(nm + ': one tile (all cones congruent)', out[nm]['n_shapes'] == 1)
    for nm in ('snub disphenoid (J84)', 'triaugmented triangular prism (J51)', 'gyroelongated square bipyramid (J17)'):
        check(nm + ': one cone shape is possible for some centre (must fail: two shapes needed from ANY centre)', out[nm]['one_shape_possible_for_some_centre'], must=False)
    # controls against #126 / earlier studies
    check('control #126: tetrahedron dihedral arccos(1/3), octahedron arccos(-1/3), icosahedron arccos(-sqrt5/3)',
          out['tetrahedron']['dihedral_classes'][0]['cos'] == '1/3' and out['octahedron']['dihedral_classes'][0]['cos'] == '-1/3'
          and out['icosahedron']['dihedral_classes'][0]['cos'] == '-1/3*r5')
    check('control: S(tetrahedron) = 6 alpha, S(octahedron) = -12 alpha, S(triangular bipyramid) = 12 alpha (two tetrahedra), S(J51) = -18 alpha (prism + three half octahedra), alpha = arccos(1/3), modulo pi Q',
          out['tetrahedron']['S_as_multiple_of_alpha_mod_piQ'] == 6 and out['octahedron']['S_as_multiple_of_alpha_mod_piQ'] == -12
          and out['triangular bipyramid (J12)']['S_as_multiple_of_alpha_mod_piQ'] == 12 and out['triaugmented triangular prism (J51)']['S_as_multiple_of_alpha_mod_piQ'] == -18)
    # Dehn controls that must come out zero: cube, triangular prism, and octahedron + 2 tetrahedra (the honeycomb)
    for mk in (S.cube, S.triangular_prism):
        sd = mk()
        H = hull(sd['F'], sd['V'])
        Z, _ = solid_Z(sd['F'], sd['V'], H, sd['elen'])
        check('control: %s has Dehn invariant 0 (exp(2iS) a root of unity, order %d)' % (sd['name'], is_root_of_unity(Z, sd['F'])), bool(is_root_of_unity(Z, sd['F'])))
    Zt, Zo, F2 = keep['tetrahedron']['Z'], keep['octahedron']['Z'], keep['tetrahedron']['F']
    check('control: octahedron + 2 tetrahedra (the tetrahedral-octahedral honeycomb) has Dehn invariant 0', bool(is_root_of_unity(Zo * Zt * Zt, F2)))
    check('control: octahedron + 1 tetrahedron has Dehn invariant 0', bool(is_root_of_unity(Zo * Zt, F2)), must=False)
    # distance controls: 24 Dec study (studies/2026-12-24-heptahedra-shell-distances), first six terms
    ctl = {'tetrahedron': [3, 6, 14, 16, 29, 29], 'octahedron': [3, 8, 13, 18, 25, 33], 'icosahedron': [3, 8, 14, 20, 29, 40]}
    for nm, t in ctl.items():
        check('control (24 Dec study): %s distinct distances per whole shell begin %s' % (nm, t), out[nm]['distinct_distances_per_whole_shell'][:6] == t)
    bad = [c for c in CHECKS if not c[3]]
    out['_checks'] = [dict(name=c[0], outcome=c[1], must_pass=c[2], as_expected=c[3]) for c in CHECKS]
    out['_final'] = 'ok' if not bad else 'FAIL'
    os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results'), exist_ok=True)
    json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'geometry.json'), 'w'), indent=1)
    print('\n%d checks, %d not as expected; %.1f s' % (len(CHECKS), len(bad), time.time() - T0))
    print('FINAL ' + out['_final'])


if __name__ == '__main__':
    main()
