"""Counts of the deltahedron builds: pieces and corners per whole shell and in the filled build; wall matching between
neighbouring cones; cover check in one cone.  Whole numbers only.  Reads ../results/geometry.json (face lists), writes
../results/counts.json.  Run on the compute host:  python3 counts.py
Study 2026-12-29-deltahedra-heptahedra (DICTO; with Claude, Anthropic).  Construction: #126 Theorems 7 and 8.
A corner is O + sum (u_i/3)(X_i - O), u whole numbers >= 0, in the cone of the face (X1, X2, X3); two corners of different cones
are the same point exactly when they have the same non-zero coordinates on the same vertices (the cones of a convex solid from an
inner point meet only in common walls and rays), so a corner is recorded as the set of (vertex, u) with u > 0."""
import json, os, itertools, time
from fractions import Fraction as Fr

T0 = time.time()
HERE = os.path.dirname(os.path.abspath(__file__))
G = json.load(open(os.path.join(HERE, '..', 'results', 'geometry.json')))
CHECKS = []
NMAX = 40


def check(name, ok, must=True):
    good = (bool(ok) == must)
    CHECKS.append(dict(name=name, outcome=bool(ok), must_pass=must, as_expected=good))
    print(('ok   ' if good else 'FAIL ') + name + ('' if must else '  [control: fails as it must]' if good else '  [control did not fail]'), flush=True)


O10 = [(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)]


def comps(d):
    return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]


def build_piece(a):
    return [(2 * a[0] + o[0], 2 * a[1] + o[1], 2 * a[2] + o[2]) for o in O10]


def window_piece(m):
    return [(2 * m[0] + 2 - o[0], 2 * m[1] + 2 - o[1], 2 * m[2] + 2 - o[2]) for o in O10]


def shell_pieces(n, windows=True):
    P = [('b', a, build_piece(a)) for a in comps(n)]
    if windows and n >= 1:
        P += [('w', m, window_piece(m)) for m in comps(n - 1)]
    return P


def key(face, u):
    return frozenset((face[i], u[i]) for i in range(3) if u[i])


# proved closed forms (README, section Counts)
def f_pieces(F, n):
    return F * (n + 1) ** 2


def f_pieces_cum(F, n):
    return F * (n + 1) * (n + 2) * (2 * n + 3) // 6


def f_corners_shell(F, V, n):
    c = F
    return (c * (9 * n * n + 15 * n + 5)) // 2 + 2 * V if n >= 1 else 3 * c + V + 1


def cone_closed(d):           # corners of the filled build of depth d in one closed cone (pyramids study, PROOFS.md: n = d + 1 layers)
    n = d + 1
    return (4 * n ** 3 + 27 * n ** 2 + 23 * n + 6) // 6


def wall_closed(d):
    return (d + 2) * (3 * d + 5) // 2


def ray_closed(d):
    return d + 2


def f_corners_cum(F, E, V, d):
    return F * cone_closed(d) - E * wall_closed(d) + V * ray_closed(d) - 1


out = {}
for name, R in G.items():
    if name.startswith('_'):
        continue
    faces = [tuple(f) for f in R['faces']]
    F, E, V = R['F'], R['E'], R['V']
    print('\n=== %s (F = %d) ===' % (name, F), flush=True)
    pieces, corners, cum_pieces, cum_corners, corners_build_only = [], [], [], [], []
    allc = set()
    tot = 0
    for n in range(NMAX + 1):
        sp = shell_pieces(n)
        cs = set()
        for f in faces:
            for _, _, cl in sp:
                for u in cl:
                    cs.add(key(f, u))
        cb = set()
        for f in faces:
            for _, _, cl in shell_pieces(n, windows=False):
                for u in cl:
                    cb.add(key(f, u))
        pieces.append(len(sp) * F)
        tot += len(sp) * F
        cum_pieces.append(tot)
        corners.append(len(cs))
        corners_build_only.append(len(cb))
        allc |= cs
        cum_corners.append(len(allc))
    D = dict(F=F, E=E, V=V, pieces_per_whole_shell=pieces, pieces_filled_build=cum_pieces, corners_per_whole_shell=corners,
             corners_filled_build=cum_corners)
    # pieces by shape
    nshape = R['n_shapes']
    byshape = [R['face_shape'].count(i) for i in range(nshape)]
    D['faces_by_shape'] = byshape
    D['pieces_per_whole_shell_by_shape'] = [[b * (n + 1) ** 2 for n in range(NMAX + 1)] for b in byshape]
    check(name + ': pieces per whole shell = F(n+1)^2, n = 0..%d (%s ...)' % (NMAX, pieces[:6]), all(pieces[n] == f_pieces(F, n) for n in range(NMAX + 1)))
    check(name + ': pieces of the filled build = F(n+1)(n+2)(2n+3)/6 (%s ...)' % cum_pieces[:6], all(cum_pieces[n] == f_pieces_cum(F, n) for n in range(NMAX + 1)))
    check(name + ': corners of whole shell n = F(9n^2+15n+5)/2 + 2V (n >= 1), 3F + V + 1 (n = 0) (%s ...)' % corners[:6], all(corners[n] == f_corners_shell(F, V, n) for n in range(NMAX + 1)))
    check(name + ': corners of the filled build of depth n = F c(n) - E w(n) + V (n+2) - 1 (%s ...)' % cum_corners[:6], all(cum_corners[n] == f_corners_cum(F, E, V, n) for n in range(NMAX + 1)))
    check(name + ': control, corner formula with one ray more', all(corners[n] == f_corners_shell(F, V + 1, n) for n in range(NMAX + 1)), must=False)
    check(name + ': control, shells WITHOUT the turned window pieces have the same corner counts (first difference at n = %s)' % next((n for n in range(NMAX + 1) if corners_build_only[n] != corners[n]), None),
          corners_build_only == corners, must=False)
    check(name + ': independent recount in exact coordinates (geometry.py), whole shells and filled build 0..8',
          R['recount_corners_per_whole_shell'] == corners[:9] and R['recount_corners_cumulative'] == cum_corners[:9])
    # wall matching between neighbouring cones (filled build of depth d, and whole shell d)
    def wall_faces(f, d, windows=True, shell_only=False):
        res = {}
        rng = [d] if shell_only else range(d + 1)
        for n in rng:
            for kind, _, cl in shell_pieces(n, windows):
                for k in range(3):
                    on = [u for u in cl if u[k] == 0]
                    if len(on) >= 3:
                        w = frozenset(i for i in range(3) if i != k)
                        res.setdefault(frozenset(f[i] for i in w), set()).add(frozenset(key(f, u) for u in on))
        return res
    okw, oks, ctl, nwalls = True, True, True, 0
    for d in range(0, 7):
        W = {f: wall_faces(f, d) for f in faces}
        Ws = {f: wall_faces(f, d, shell_only=True) for f in faces}
        Wn = {f: wall_faces(f, d, windows=False) for f in faces}
        for f, g in itertools.combinations(faces, 2):
            e = frozenset(f) & frozenset(g)
            if len(e) == 2:
                nwalls += 1
                okw &= W[f][e] == W[g][e]
                oks &= Ws[f][e] == Ws[g][e]
                if d >= 1:
                    ctl &= (W[f][e] != Wn[g][e])
    check(name + ': on every wall the two neighbouring cones show the same faces (filled build, depths 0..6; %d wall tests)' % nwalls, okw)
    check(name + ': the same for each whole shell 0..6 alone', oks)
    check(name + ': control, neighbour without its window pieces shows the same wall faces (depths 1..6)', not ctl, must=False)
    D['formula_corners_per_whole_shell'] = 'F(9n^2+15n+5)/2 + 2V for n >= 1; 3F + V + 1 for n = 0'
    out[name] = D
    print('   pieces/shell %s\n   pieces filled %s\n   corners/shell %s\n   corners filled %s' % (pieces[:10], cum_pieces[:10], corners[:10], cum_corners[:10]), flush=True)

# controls against the earlier studies (#126 builds)
check('control #126 / 21 Dec study: pieces to depth 3 are T 120, O 240, I 600', (out['tetrahedron']['pieces_filled_build'][3], out['octahedron']['pieces_filled_build'][3], out['icosahedron']['pieces_filled_build'][3]) == (120, 240, 600))
for nm, f in (('tetrahedron', lambda n: 18 * n * n + 30 * n + 18), ('octahedron', lambda n: 36 * n * n + 60 * n + 32), ('icosahedron', lambda n: 90 * n * n + 150 * n + 74)):
    check('control, 24 Dec study: %s corners of whole shell n (n >= 1) = its proved formula' % nm, all(out[nm]['corners_per_whole_shell'][n] == f(n) for n in range(1, NMAX + 1)))
check('control, 29 Dec pyramids study: octahedron build 8, 40, 112, 240 pieces', out['octahedron']['pieces_filled_build'][:4] == [8, 40, 112, 240])
check('control #126 Theorem 8: icosahedron skins 20, 80, 180, 320 pieces', out['icosahedron']['pieces_per_whole_shell'][:4] == [20, 80, 180, 320])

# one cone: the filled build of depth d covers sum s < d + 1 exactly once (cells of the lattice; points with eighth-coordinates,
# never on a boundary); with the bound d + 2 it fails (control, as #126's Lean control)
def cover(d, bound):
    fr = [Fr(1, 8), Fr(3, 8), Fr(5, 8), Fr(7, 8)]
    bad = 0
    tested = 0
    for a in itertools.product(range(bound + 1), repeat=3):
        for x in itertools.product(fr, repeat=3):
            s = sum(a) + sum(x)
            if s >= bound:
                continue
            tested += 1
            cnt = 0
            # build piece at cell n: fractional sum < 3/2, n1+n2+n3 <= d; window piece at cell m: fractional sum > 3/2, sum m <= d-1
            for n in comps_upto(d):
                if n == a and sum(x) < Fr(3, 2):
                    cnt += 1
            for m in comps_upto(d - 1):
                if m == a and sum(x) > Fr(3, 2):
                    cnt += 1
            if cnt != 1:
                bad += 1
    return tested, bad


def comps_upto(d):
    return [c for n in range(d + 1) for c in comps(n)] if d >= 0 else []


okc, ctlc, tt = True, True, 0
for d in range(0, 4):
    t, b = cover(d, d + 1)
    tt += t
    okc &= (b == 0)
    t2, b2 = cover(d, d + 2)
    ctlc &= (b2 > 0)
check('one cone: every test point with s1+s2+s3 < d+1 lies in exactly one piece of the filled build, d = 0..3 (%d points)' % tt, okc)
check('one cone: control, the same with the bound d+2', not ctlc, must=False)

bad = [c for c in CHECKS if not c['as_expected']]
out['_checks'] = CHECKS
out['_final'] = 'ok' if not bad else 'FAIL'
json.dump(out, open(os.path.join(HERE, '..', 'results', 'counts.json'), 'w'), indent=1)
print('\n%d checks, %d not as expected; %.1f s' % (len(CHECKS), len(bad), time.time() - T0))
print('FINAL ' + out['_final'])
