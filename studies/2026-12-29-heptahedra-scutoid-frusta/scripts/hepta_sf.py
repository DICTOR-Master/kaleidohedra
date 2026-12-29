#!/usr/bin/env python3
"""Is every DICTO heptahedron a Scutoid-Frustum?  Exact check, piece by piece.
Study 2026-12-29-heptahedra-scutoid-frusta (DICTO, tie 2 of the loose ends, 29 Dec 2026; with Claude, Anthropic).

Definition used (settled by DICTO 25 Nov 2026, study 2026-11-24-scutoid-frusta-enumeration, convex tier): a convex
polyhedron with two disjoint faces chosen as ends; every corner has three edges; every other (lateral) face shares an
edge with at least one end; k = number of corners on neither end.  A type = solid + chosen ends, mirror images one type.

What is done, all in exact arithmetic (number fields of study 2026-12-29-deltahedra-heptahedra, scripts/field.py):
 1. the 45 stored types are re-read and given a canonical code by a method written here (flags; independent of the
    enumeration's own code); the 45 codes must be pairwise different and the ids must agree with type_list.json;
 2. each piece is built from its tetrahedron, its convex hull taken, every pair of faces tried as ends, every reading
    named by its code;
 3. controls that must pass and controls that must fail.
Run on the compute host:  python3 hepta_sf.py   (writes ../results/hepta_sf.json; a few seconds)."""
import itertools, json, os, sys, time, collections
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
STUDIES = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(STUDIES, '2026-12-29-deltahedra-heptahedra', 'scripts'))
import mpmath as mp
from field import Field, sub, add, dot, cross, smul
import solids as S

T0 = time.time()
CHECKS = []


def check(name, ok, must=True):
    good = (bool(ok) == must)
    CHECKS.append(dict(name=name, outcome=bool(ok), must_pass=must, as_expected=good))
    print(('ok   ' if good else 'FAIL ') + name + ('' if must else ('  [control: fails as it must]' if good else '  [control did not fail]')), flush=True)
    return good


# ---------------------------------------------------------------- combinatorics: readings and canonical codes
def structure(faces, nV):
    """faces: list of frozensets of corner indices of a convex polyhedron."""
    vf = {v: [i for i, f in enumerate(faces) if v in f] for v in range(nV)}
    fadj = {i: set() for i in range(len(faces))}
    edges = set()
    for a, b in itertools.combinations(range(len(faces)), 2):
        c = faces[a] & faces[b]
        assert len(c) <= 2
        if len(c) == 2:
            fadj[a].add(b); fadj[b].add(a); edges.add(frozenset(c))
    return dict(faces=faces, nV=nV, vf=vf, fadj=fadj, edges=edges, simple=all(len(x) == 3 for x in vf.values()),
                euler=nV - len(edges) + len(faces))


def readings(st, need_simple=True):
    """All unordered pairs of faces that make the solid a convex Scutoid-Frustum; each as (a, b, n, m, k), n <= m."""
    out = []
    if need_simple and not st['simple']:
        return out
    F = st['faces']
    for a, b in itertools.combinations(range(len(F)), 2):
        if F[a] & F[b]:
            continue                                   # ends must be disjoint
        if all((a in st['fadj'][i]) or (b in st['fadj'][i]) for i in range(len(F)) if i not in (a, b)):
            n, m = sorted((len(F[a]), len(F[b])))
            out.append((a, b, n, m, st['nV'] - len(F[a]) - len(F[b])))
    return out


def why_not(st, a, b):
    F = st['faces']
    if F[a] & F[b]:
        return 'ends share a corner'
    bad = [i for i in range(len(F)) if i not in (a, b) and a not in st['fadj'][i] and b not in st['fadj'][i]]
    return ('lateral face(s) %s meet no end' % bad) if bad else 'ok'


def code(st, ends=()):
    """Canonical code of (simple polyhedron, set of marked faces), mirror images and exchange of the marks allowed.
    Flags (corner, edge, face); from each starting flag the three flag moves label corners in order of first visit."""
    assert st['simple']
    F, vf = st['faces'], st['vf']
    ends = set(ends)
    nb = {}
    for e in st['edges']:
        a, b = tuple(e)
        nb.setdefault(a, set()).add(b); nb.setdefault(b, set()).add(a)
    best = None
    for v0 in range(st['nV']):
        for w0 in nb[v0]:
            for f0 in [f for f in vf[v0] if w0 in F[f]]:
                lab = {}; seen = set(); queue = [(v0, w0, f0)]; seen.add((v0, w0, f0))
                i = 0
                while i < len(queue):
                    v, w, f = queue[i]; i += 1
                    if v not in lab:
                        lab[v] = len(lab)
                    w1 = [x for x in nb[v] if x in F[f] and x != w][0]              # other edge of f at v
                    f2 = [g for g in vf[v] if w in F[g] and g != f][0]               # other face on the edge
                    for fl in ((w, v, f), (v, w1, f), (v, w, f2)):
                        if fl not in seen:
                            seen.add(fl); queue.append(fl)
                assert len(lab) == st['nV']
                c = tuple(sorted((1 if i in ends else 0, tuple(sorted(lab[v] for v in f))) for i, f in enumerate(F)))
                if best is None or c < best:
                    best = c
    return best


# ---------------------------------------------------------------- the 45 stored types
def load_types():
    D = os.path.join(STUDIES, '2026-11-24-scutoid-frusta-enumeration', 'data')
    J = json.load(open(os.path.join(D, 'types_n8_k2.json')))
    T = J['types']
    T.sort(key=lambda t: (t['small_end'], t['large_end'], t['k'], t['vertices'], json.dumps(t['events'])))   # as checks.py
    cnt = collections.Counter((t['small_end'], t['large_end'], t['k']) for t in T)
    per = collections.Counter()
    rows = json.load(open(os.path.join(D, 'type_list.json')))['rows']
    ids, noend, agree = {}, collections.defaultdict(list), True
    for t, r in zip(T, rows):
        g = (t['small_end'], t['large_end'], t['k']); per[g] += 1
        tid = 'SF %d-%d-%d' % g + ('.%d' % per[g] if cnt[g] > 1 else '')
        faces = [frozenset(t['faces'][str(i)]) for i in range(len(t['faces']))]
        st = structure(faces, t['vertices'])
        lat = sorted(len(f) for f in faces[2:])
        agree &= (tid == r['id'] and lat == r['lateral_face_sides'] and st['simple'] and st['euler'] == 2
                  and (0, 1) in [(a, b) for a, b, *_ in readings(st)])
        c = code(st, (0, 1))
        agree &= c not in ids
        ids[c] = tid
        noend[code(st)].append(tid)
    return ids, sorted(v for v in noend.values() if len(v) > 1), len(T), agree


# ---------------------------------------------------------------- exact hull
def hull(V):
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
        faces.setdefault(on, nv)
    fl = sorted(faces, key=lambda f: sorted(f))
    used = set().union(*fl)
    return fl, [faces[f] for f in fl], len(used) == n


QQ = Field([])


def qpt(p):
    return tuple(QQ.const(x) for x in p)


def cut_simplex(cuts, upper=None):
    """Corners (exact, in the coordinates s of O + sum s_i (X_i - O)) of {s_i >= 0, sum s <= 1, s_i <= 1 - cuts[i]}
    (cuts[i] = None: corner i not cut).  upper = 3/2 instead gives the half parallelepiped {0 <= s_i <= 1, sum <= 3/2}."""
    planes = [((-1, 0, 0), Fr(0)), ((0, -1, 0), Fr(0)), ((0, 0, -1), Fr(0))]
    if upper is None:
        planes.append(((1, 1, 1), Fr(1)))
        for i, c in enumerate(cuts):
            if c is not None:
                planes.append((tuple(1 if j == i else 0 for j in range(3)), 1 - Fr(c)))
    else:
        sgn, val = upper
        planes.append(((sgn, sgn, sgn), sgn * Fr(val)))
        for i in range(3):
            planes.append((tuple(1 if j == i else 0 for j in range(3)), Fr(1)))
    pts = set()
    for a, b, c in itertools.combinations(planes, 3):
        M = [a[0], b[0], c[0]]
        det = lambda m: (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
                         + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))
        D = det(M)
        if D == 0:
            continue
        rhs = [a[1], b[1], c[1]]
        x = []
        for col in range(3):
            Mc = [list(r) for r in M]
            for row in range(3):
                Mc[row][col] = rhs[row]
            x.append(Fr(det(Mc), D))
        if all(sum(Fr(p[0][q]) * x[q] for q in range(3)) <= p[1] for p in planes):
            pts.add(tuple(x))
    return sorted(pts)


def analyse_points(V, ids):
    faces, normals, on_hull = hull(V)
    st = structure(faces, len(V))
    R = readings(st)
    named = []
    for a, b, n, m, k in R:
        named.append(dict(ends=(a, b), n=n, m=m, k=k, type=ids.get(code(st, (a, b)), 'outside the 45-type table (n, m <= 8, k <= 2)')))
    return dict(st=st, normals=normals, on_hull=on_hull, readings=named, sides=sorted(len(f) for f in faces))


# ---------------------------------------------------------------- the piece H(T), corners labelled
def piece(O, X):
    d = [sub(x, O) for x in X]
    P, lab = [O], ['O']
    for i in range(3):
        P.append(add(O, smul(Fr(2, 3), d[i]))); lab.append(('ray', i))
    for i in range(3):
        for j in range(3):
            if i != j:
                P.append(add(add(O, smul(Fr(2, 3), d[i])), smul(Fr(1, 3), d[j]))); lab.append(('edge', i, j))
    return P, lab


def analyse_piece(name, O, X, ids, out):
    """Full check of one heptahedron.  Returns the record."""
    P, lab = piece(O, X)
    d = [sub(x, O) for x in X]
    vol6 = dot(d[0], cross(d[1], d[2]))
    A = analyse_points(P, ids)
    st = A['st']
    idx = {l: i for i, l in enumerate(lab)}
    tri = [frozenset([idx[('ray', i)]] + [idx[('edge', i, j)] for j in range(3) if j != i]) for i in range(3)]
    pen = [frozenset([idx['O']] + [idx[('ray', j)] for j in range(3) if j != i]
                     + [idx[('edge', j, k)] for j in range(3) for k in range(3) if j != k and i not in (j, k)]) for i in range(3)]
    hexa = frozenset(idx[('edge', i, j)] for i in range(3) for j in range(3) if i != j)
    F = st['faces']
    ok_shape = (not vol6.is_zero() and A['on_hull'] and len(P) == 10 and A['sides'] == [3, 3, 3, 5, 5, 5, 6] and st['simple']
                and st['euler'] == 2 and len(st['edges']) == 15 and set(F) == set(tri + pen + [hexa]))
    fi = {f: i for i, f in enumerate(F)}
    want = sorted(tuple(sorted((fi[pen[i]], fi[tri[i]]))) for i in range(3)) if ok_shape else None
    got = sorted(tuple(sorted(r['ends'])) for r in A['readings'])
    ok_read = ok_shape and got == want and all(r['type'] == 'SF 3-5-2.2' and (r['n'], r['m'], r['k']) == (3, 5, 2) for r in A['readings'])
    # ends parallel; end areas 1 : 7 (vector areas, exact)
    par = area = ok_shape
    if ok_shape:
        for i in range(3):
            j, k = [q for q in range(3) if q != i]
            nt, npn = A['normals'][fi[tri[i]]], A['normals'][fi[pen[i]]]
            par &= all(x.is_zero() for x in cross(nt, npn)) and dot(nt, npn).sign() < 0
            at = cross(sub(P[idx[('edge', i, j)]], P[idx[('ray', i)]]), sub(P[idx[('edge', i, k)]], P[idx[('ray', i)]]))
            cyc = [idx['O'], idx[('ray', j)], idx[('edge', j, k)], idx[('edge', k, j)], idx[('ray', k)]]
            ap = tuple(QQ.const(0) * vol6 for _ in range(3))
            for q in range(1, 4):
                ap = add(ap, cross(sub(P[cyc[q]], P[cyc[0]]), sub(P[cyc[q + 1]], P[cyc[0]])))
            area &= all((ap[q] - at[q] * 7).is_zero() for q in range(3)) or all((ap[q] + at[q] * 7).is_zero() for q in range(3))
    # which readings are alike: symmetries of T fixing O = permutations of the outer corners keeping all distances
    n2 = lambda v: dot(v, v)
    Dm = [[n2(sub(X[a], X[b])) for b in range(3)] for a in range(3)]
    dO = [n2(d[a]) for a in range(3)]
    perms = [p for p in itertools.permutations(range(3))
             if all(dO[p[a]] == dO[a] for a in range(3)) and all(Dm[p[a]][p[b]] == Dm[a][b] for a in range(3) for b in range(3))]
    orb = len({frozenset(p[i] for p in perms) for i in range(3)})
    rec = dict(piece=name, corners=len(P), edges=len(st['edges']), faces=A['sides'], convex=A['on_hull'], three_edges_at_every_corner=st['simple'],
               readings=[dict(ends='pentagon on the wall opposite outer corner %d + triangle cut at outer corner %d' % (i + 1, i + 1), n=3, m=5, k=2,
                              type='SF 3-5-2.2') for i in range(3)] if ok_read else [dict(r, ends=list(r['ends'])) for r in A['readings']],
               number_of_readings=len(A['readings']), ends_parallel=bool(par), end_areas_1_to_7=bool(area),
               symmetries_fixing_O=len(perms), readings_up_to_symmetry=orb,
               hexagon_touches_all_other_faces=bool(ok_shape and len(st['fadj'][fi[hexa]]) == 6),
               convex_scutoid_frustum=bool(ok_read))
    out.append(rec)
    return ok_shape, ok_read, par, area, rec


def centroid(F, pts):
    return tuple(sum((p[i] for p in pts), F.const(0)) * Fr(1, len(pts)) for i in range(3))


def face_cycle(face, V, faces_all):
    """Corners of a face in cyclic order: neighbours on the face = corners sharing a second face."""
    fs = sorted(face)
    def nbrs(v):
        return [w for w in fs if w != v and sum(1 for g in faces_all if v in g and w in g) == 2]
    cyc = [fs[0]]; prev = None
    while True:
        nx = [w for w in nbrs(cyc[-1]) if w != prev]
        prev = cyc[-1]
        if nx[0] == cyc[0] and len(cyc) > 2:
            break
        cyc.append(nx[0])
        if len(cyc) == len(fs):
            break
    return cyc


def tetrahedra_of(sd):
    """#126: centre pyramids over triangular faces; (centre, face centre, two ends of an edge) over other faces."""
    F, V = sd['F'], sd['V']
    faces, normals, on_hull = hull(V)
    assert on_hull
    O = centroid(F, V)
    assert all(dot(normals[i], sub(O, V[min(f)])).sign() < 0 for i, f in enumerate(faces))
    out = []
    for f in faces:
        if len(f) == 3:
            out.append((O, [V[i] for i in sorted(f)]))
        else:
            cyc = face_cycle(f, V, faces)
            assert len(cyc) == len(f)
            C = centroid(F, [V[i] for i in cyc])
            for q in range(len(cyc)):
                out.append((O, [C, V[cyc[q]], V[cyc[(q + 1) % len(cyc)]]]))
    return out, len(faces)


def dodecahedron():
    F = S.F_5()
    c = F.const
    ph = (F.gen(0) + 1) * Fr(1, 2)
    ih = ph - 1
    z = c(0)
    V = [(c(a), c(b), c(d)) for a in (1, -1) for b in (1, -1) for d in (1, -1)]
    for s1 in (1, -1):
        for s2 in (1, -1):
            V += [(z, ih * s1, ph * s2), (ih * s1, ph * s2, z), (ph * s2, z, ih * s1)]
    return dict(name='dodecahedron', F=F, V=V)


def shape_key(O, X):
    n2 = lambda v: dot(v, v)
    d = sorted([(n2(sub(X[a], O)).num(), a) for a in range(3)])
    o = [a for _, a in d]
    return (tuple(n2(sub(X[a], O)) for a in o), )


def main():
    out = dict(study='2026-12-29-heptahedra-scutoid-frusta', definition='convex tier, settled 25 Nov 2026')
    ids, multi, ntypes, agree = load_types()
    check('the 45 stored types: re-read; ids as in type_list.json; codes written here pairwise different (%d types)' % ntypes, agree and ntypes == 45 and len(ids) == 45)
    expect_multi = sorted([sorted(x) for x in (['SF 3-3-2', 'SF 3-4-1'], ['SF 3-5-2.1', 'SF 4-4-2.1'], ['SF 4-4-2.3', 'SF 5-5-0'],
                                                ['SF 4-6-2.2', 'SF 5-5-2.3'], ['SF 4-6-2.3', 'SF 5-5-2.1'])])
    check('control: the five "same solid, other ends" groups of the enumeration study are found again by the code written here',
          sorted(sorted(x) for x in multi) == expect_multi)
    out['same_solid_other_ends'] = multi

    # ---- 1. the piece in the coordinates of its own tetrahedron (covers every tetrahedron: affine maps keep faces,
    #         convexity, corners, parallel planes and ratios of parallel areas)
    print('\n-- the piece in its own coordinates (any tetrahedron)')
    pieces = []
    P0 = qpt((0, 0, 0)); X0 = [qpt((1, 0, 0)), qpt((0, 1, 0)), qpt((0, 0, 1))]
    a, b, c, d, rec = analyse_piece('H(T) in the coordinates of T (any tetrahedron)', P0, X0, ids, pieces)
    check('unit tetrahedron: 10 corners, 15 edges, faces 3 3 3 5 5 5 6, convex, three edges at every corner', a)
    check('unit tetrahedron: exactly three readings, each pentagon wall + the triangle cut opposite, each SF 3-5-2.2 (n 3, m 5, k 2)', b)
    check('unit tetrahedron: the two ends of every reading are parallel', c)
    check('unit tetrahedron: end areas 1 : 7 in every reading', d)
    V = [qpt(p) for p in cut_simplex((Fr(1, 3),) * 3)]
    A = analyse_points(V, ids)
    check('the same solid from its seven face planes (independent build): three readings, all SF 3-5-2.2',
          len(V) == 10 and [r['type'] for r in A['readings']] == ['SF 3-5-2.2'] * 3)
    st = A['st']
    hexi = [i for i, f in enumerate(st['faces']) if len(f) == 6][0]
    tris = [i for i, f in enumerate(st['faces']) if len(f) == 3]
    check('control: the hexagon as an end fails with every other face (it shares a corner with each)',
          any(not (st['faces'][hexi] & st['faces'][j]) for j in range(7) if j != hexi), must=False)
    check('control: two cut triangles as ends fail (the third triangle meets neither)', why_not(st, tris[0], tris[1]) == 'ok', must=False)
    out['why_two_triangles_fail'] = why_not(st, tris[0], tris[1])

    # ---- 2. #126: the five Platonic pieces
    print('\n-- #126: the heptahedra of the five Platonic solids')
    plat = [('T', S.tetrahedron()), ('C', S.cube()), ('O', S.octahedron()), ('D', dodecahedron()), ('I', S.icosahedron())]
    expect_n = dict(T=4, C=24, O=8, D=60, I=20)
    for key, sd in plat:
        tets, nf = tetrahedra_of(sd)
        shapes = {}
        for O, X in tets:
            shapes.setdefault(shape_key(O, X), (O, X))
        check('%s (%s): %d tetrahedra from the centre, one shape (centre-to-corner distances)' % (key, sd['name'], len(tets)), len(tets) == expect_n[key] and len(shapes) == 1)
        allok = True
        for q, (O, X) in enumerate(tets):
            tmp = []
            a, b, c, d, rec = analyse_piece('%s piece %d' % (key, q), O, X, ids, tmp)
            allok &= a and b and c and d
            if q == 0:
                rec['piece'] = "#126 %s: the %s's heptahedron (%d in the body)" % (key, sd['name'].replace(' (control)', ''), len(tets))
                pieces.append(rec)
        check('%s: every one of the %d pieces: convex, simple, exactly three readings, all SF 3-5-2.2, ends parallel, areas 1 : 7' % (key, len(tets)), allok)

    # ---- 3. the deltahedra
    print('\n-- the eight convex deltahedra (study 2026-12-29-deltahedra-heptahedra)')
    expect_shapes = {'tetrahedron': 1, 'triangular bipyramid (J12)': 1, 'octahedron': 1, 'pentagonal bipyramid (J13)': 1, 'snub disphenoid (J84)': 2,
                     'triaugmented triangular prism (J51)': 2, 'gyroelongated square bipyramid (J17)': 2, 'icosahedron': 1}
    nshapes = 0
    for make in S.DELTAHEDRA:
        sd = make()
        tets, nf = tetrahedra_of(sd)
        shapes = collections.OrderedDict()
        for O, X in tets:
            shapes.setdefault(shape_key(O, X), []).append((O, X))
        check('%s: %d faces, %d piece shape(s) as in the deltahedra study' % (sd['name'], nf, len(shapes)), len(tets) == nf and len(shapes) == expect_shapes[sd['name']])
        nshapes += len(shapes)
        allok = True
        for sh, (key, members) in enumerate(shapes.items()):
            for q, (O, X) in enumerate(members):
                tmp = []
                a, b, c, d, rec = analyse_piece('', O, X, ids, tmp)
                allok &= a and b and c and d
                if q == 0:
                    rec['piece'] = '%s, shape %d of %d (%d faces)' % (sd['name'], sh + 1, len(shapes), len(members))
                    pieces.append(rec)
        check('%s: every piece: convex, simple, exactly three readings, all SF 3-5-2.2, ends parallel, areas 1 : 7' % sd['name'], allok)
    check('deltahedra: 11 piece shapes in all', nshapes == 11)
    out['pieces'] = pieces

    # ---- 4. other cuts and controls
    print('\n-- other cuts, controls')
    ctl = []

    def run(name, V, expect, must=True, need=None):
        A = analyse_points(V, ids)
        types = sorted(collections.Counter(r['type'] if r['type'].startswith('SF') else 'n %d, m %d, k %d (outside the table)' % (r['n'], r['m'], r['k'])
                                           for r in A['readings']).items())
        ctl.append(dict(solid=name, corners=len(V), faces=A['sides'], three_edges_at_every_corner=A['st']['simple'], readings=types))
        ok = (types == sorted(expect.items())) if need is None else need(A, types)
        check(name + ': readings ' + (', '.join('%s x %d' % t for t in types) if types else 'none'), ok if must else bool(types), must)
        return A

    for cuts in ((Fr(1, 4),) * 3, (Fr(2, 5),) * 3, (Fr(1, 2), Fr(1, 4), Fr(1, 4)), (Fr(1, 10), Fr(1, 5), Fr(3, 5))):
        run('tetrahedron cut at three corners by %s (c_i + c_j < 1)' % ', '.join(str(x) for x in cuts), [qpt(p) for p in cut_simplex(cuts)], {'SF 3-5-2.2': 3})
    run('half parallelepiped s1 + s2 + s3 <= 3/2 (Proposition 3 of #126)', [qpt(p) for p in cut_simplex(None, (1, Fr(3, 2)))], {'SF 3-5-2.2': 3})
    for sgn, nm in ((1, 'H: sum <= 3/2'), (-1, "H': sum >= 3/2")):
        pts = cut_simplex(None, (sgn, Fr(3, 2)))
        A = analyse_points([qpt(p) for p in pts], ids)
        okslab = len(A['readings']) == 3
        for r in A['readings']:
            a, b = r['ends']
            fa, fb = A['st']['faces'][a], A['st']['faces'][b]
            okslab &= any({frozenset(i for i, p in enumerate(pts) if p[ax] == 0), frozenset(i for i, p in enumerate(pts) if p[ax] == 1)} == {fa, fb} for ax in range(3))
        check('slab: in the unit cell, %s: the ends of the three readings are exactly its faces in the planes s_i = 0 and s_i = 1 (i = 1, 2, 3)' % nm, okslab)
    run('control: uncut tetrahedron', [qpt(p) for p in cut_simplex((None, None, None))], {}, must=False)
    run('tetrahedron, one corner cut (a triangular frustum)', [qpt(p) for p in cut_simplex((Fr(1, 3), None, None))], {'SF 3-3-0': 1})
    run('tetrahedron, two corners cut', [qpt(p) for p in cut_simplex((Fr(1, 3), Fr(1, 3), None))], None, need=lambda A, t: True)
    run('control: tetrahedron cut at three corners by a half (cuts meet: corners with four edges)', [qpt(p) for p in cut_simplex((Fr(1, 2),) * 3)], {}, must=False)
    # all four corners cut = truncated tetrahedron
    tt = set()
    base = [(3, 1, 1), (1, 3, 1), (1, 1, 3)]
    for p in base:
        for sx, sy, sz in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)):
            tt.add((p[0] * sx, p[1] * sy, p[2] * sz))
    run('truncated tetrahedron (all four corners cut)', [qpt(p) for p in sorted(tt)], {'n 3, m 6, k 3 (outside the table)': 4})
    run('triangular prism', S.triangular_prism()['V'], {'SF 3-3-0': 1})
    run('cube', S.cube()['V'], {'SF 4-4-0': 3})
    pb = S.pentagonal_bipyramid()
    Fp = pb['F']
    pris = [(v[0], v[1], Fp.const(z)) for v in pb['V'][:5] for z in (0, 1)]
    run('pentagonal prism', pris, {'SF 5-5-0': 1, 'SF 4-4-2.3': 5})
    run('regular dodecahedron', dodecahedron()['V'], {'n 5, m 5, k 10 (outside the table)': 6})
    run('control: octahedron (four edges at every corner)', S.octahedron()['V'], {}, must=False)
    Ai = analyse_points(S.icosahedron()['V'], ids)
    check('control: icosahedron: no pair of faces passes "every lateral face meets an end", even dropping the three-edge rule',
          bool(readings(Ai['st'], need_simple=False)), must=False)
    Ao = analyse_points(S.octahedron()['V'], ids)
    out['octahedron_pairs_without_three_edge_rule'] = len(readings(Ao['st'], need_simple=False))
    out['controls'] = ctl

    bad = [c for c in CHECKS if not c['as_expected']]
    out['checks'] = CHECKS
    out['final'] = 'ok' if not bad else 'FAIL'
    os.makedirs(os.path.join(HERE, '..', 'results'), exist_ok=True)
    json.dump(out, open(os.path.join(HERE, '..', 'results', 'hepta_sf.json'), 'w'), indent=1, default=str)
    print('\n%d checks, %d not as expected; %.1f s' % (len(CHECKS), len(bad), time.time() - T0))
    print('FINAL ' + out['final'])
    sys.exit(0 if not bad else 1)


if __name__ == '__main__':
    main()
