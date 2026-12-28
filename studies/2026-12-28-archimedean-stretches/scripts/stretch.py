"""Every stretch of the 5 Platonic and 13 Archimedean solids along every class of rotation axis (Concordance gap #49).

Purpose: for each solid P and each class of rotation axis (under the full symmetry group of P; rotations only for the snubs)
compute exactly S = hull(P u (P + e u)), e = edge, u = unit axis vector, and record faces by polygon type, V, E, F, Euler,
regular-faced or not, equal-edged or not, the symmetry kept, and identity among known solids.

Exactness.
 * Face structure: computed exactly for u_q = q a (a the exact axis vector from the rotation matrix, q > 0 rational chosen
   near e/|a|).  The face structure of P + [0, lambda a] is the same for EVERY lambda > 0 (its normal fan is the common
   refinement of the fan of P and the fan of the segment, which does not depend on lambda), so it is the face structure of
   the equal-edged stretch lambda = e/|a| (which may need sqrt3 or sqrt(phi + 2), not in the field).  A float hull at
   lambda = e/|a| (90-digit values) is compared as a cross-check only.
 * Every edge of S is classified exactly: a translate of an edge of P (length e), a translate of the slide (length e), or a
   slide merged with an edge of P parallel to u (length 2e).
 * Faces: a face with normal n, n.a != 0, is a translate of a face of P (checked exactly: regular); n.a = 0 gives either a
   face of P parallel to u widened by the slide (never regular: see README) or a belt parallelogram (edge d of P) + slide,
   which in the equal-edged stretch is a rhombus with cos^2 = (d.a)^2/(|d|^2 |a|^2) (exact), a square iff d.a = 0.
 * Symmetry kept: the elements g of Sym(P) with g a = +-a, each checked exactly to map S onto S (x -> g x, or g x + e u when
   g a = -a).  Full symmetry order of S_e also counted numerically (cross-check).
 * Known solids: regular-faced stretches matched against the app's 92 Johnson solids, Platonic, Archimedean, prisms and
   antiprisms (face counts, then sorted distances; reference data are floats); prisms and zonohedra detected exactly.
usage: python stretch.py OUTDIR
"""
import sys, os, json, math, itertools, time
from fractions import Fraction as Fr
import numpy as np
import mpmath as mp
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom

OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results')
os.makedirs(OUT, exist_ok=True)
LOG = open(os.path.join(OUT, 'stretch.log'), 'w')
CHECKS = []


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s)
    LOG.write(s + '\n')
    LOG.flush()


def check(label, ok):
    CHECKS.append((label, bool(ok)))
    say(('PASS ' if ok else 'FAIL ') + label)
    return ok


NGON = {3: 'triangle', 4: 'square', 5: 'pentagon', 6: 'hexagon', 7: 'heptagon', 8: 'octagon', 9: 'enneagon', 10: 'decagon',
        12: 'dodecagon'}


def ident(M):
    return all((M[i][j] - (1 if i == j else 0)).is_zero() for i in range(3) for j in range(3))


def rot_axis(g):
    F = g[0][0].F
    tr = g[0][0] + g[1][1] + g[2][2]
    S = [[g[i][j] + g[j][i] - ((tr - 1) if i == j else F.zero) for j in range(3)] for i in range(3)]
    for j in range(3):
        col = (S[0][j], S[1][j], S[2][j])
        if not vzero(col):
            return col
    raise AssertionError


def order(g):
    M, k = g, 1
    while not ident(M):
        M = matmul(M, g)
        k += 1
        assert k <= 10
    return k


def parallel(a, b):
    return vzero(cross(a, b))


# ---- reference solids (app data, floats) --------------------------------------------------------------------------
REF = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'app_solids.json')))


def ref_sig(entry):
    cnt = {}
    for f in entry['faces']:
        cnt[len(f)] = cnt.get(len(f), 0) + 1
    return len(entry['vertices']), tuple(sorted(cnt.items()))


def dist_sig(X):
    X = np.asarray(X, float)
    D = np.sqrt(((X[:, None, :] - X[None, :, :]) ** 2).sum(-1))[np.triu_indices(len(X), 1)]
    D = np.sort(D)
    return D / D[0]


def match_known(Xe, V, facecnt):
    """Xe: float corners of S_e; facecnt: {n: count} (all regular). Returns list of matching reference names."""
    sig = (V, tuple(sorted(facecnt.items())))
    ds = dist_sig(Xe)
    out = []
    for name, ent in REF.items():
        if ref_sig(ent) == sig:
            dr = dist_sig(ent['vertices'])
            if len(dr) == len(ds) and np.max(np.abs(dr - ds)) < 1e-6:
                out.append(name)
            else:
                out.append(name + ' (counts only, NOT congruent)')
    return out


# ---- numeric symmetry count of S_e ------------------------------------------------------------------------------------
def sym_count(X):
    X = np.asarray(X, float)
    c = X.mean(axis=0)
    Y = X - c
    r = np.linalg.norm(Y, axis=1)
    n = len(Y)
    # frame: three corners spanning space
    b = [0]
    for i in range(1, n):
        if len(b) == 1 and np.linalg.norm(np.cross(Y[b[0]], Y[i])) > 1e-6:
            b.append(i)
        elif len(b) == 2 and abs(np.linalg.det(Y[[b[0], b[1], i]])) > 1e-6:
            b.append(i)
            break
    B = Y[b].T
    Binv = np.linalg.inv(B)
    D = np.sqrt(((Y[:, None] - Y[None]) ** 2).sum(-1))
    keyset = np.round(Y, 6)
    S = set(map(tuple, keyset))
    cnt = 0
    c0 = [i for i in range(n) if abs(r[i] - r[b[0]]) < 1e-7]
    for i0 in c0:
        c1 = [i for i in range(n) if abs(r[i] - r[b[1]]) < 1e-7 and abs(D[i0, i] - D[b[0], b[1]]) < 1e-7]
        for i1 in c1:
            c2 = [i for i in range(n) if abs(r[i] - r[b[2]]) < 1e-7 and abs(D[i0, i] - D[b[0], b[2]]) < 1e-7
                  and abs(D[i1, i] - D[b[1], b[2]]) < 1e-7]
            for i2 in c2:
                Qm = Y[[i0, i1, i2]].T @ Binv
                if np.max(np.abs(Qm.T @ Qm - np.eye(3))) > 1e-7:
                    continue
                Z = np.round(Y @ Qm.T, 6)
                if all(tuple(z) in S for z in Z):
                    cnt += 1
    return cnt


def schoenflies(G, a, F):
    """G: list of exact matrices with g a = +-a."""
    rots = [g for g in G if det3(g) == F.one]
    imp = [g for g in G if det3(g) != F.one]
    fix_rot = [g for g in rots if vzero(vsub(matvec(g, a), a))]
    n = len(fix_rot)
    D_type = any(not vzero(vsub(matvec(g, a), a)) for g in rots)
    if not imp:
        return (f'D{n}' if D_type else f'C{n}'), len(G)
    # horizontal mirror: I - 2 a a^T / |a|^2
    aa = dot(a, a)
    sh = tuple(tuple((F.one if i == j else F.zero) - a[i] * a[j] * 2 / aa for j in range(3)) for i in range(3))
    has_sh = any(mkey(g) == mkey(sh) for g in imp)
    if D_type:
        return (f'D{n}h' if has_sh else f'D{n}d'), len(G)
    if all(vzero(vsub(matvec(g, a), a)) for g in imp):
        return (f'C{n}v' if n > 1 else 'Cs'), len(G)
    if has_sh:
        return (f'C{n}h' if n > 1 else 'Cs'), len(G)
    return (f'S{2 * n}' if n > 1 else 'Ci'), len(G)


# ---- one stretch -----------------------------------------------------------------------------------------------------
def stretch(name, sol, a, label):
    F = sol['field']
    P = sol['verts']
    H = sol['hull']
    e = math.sqrt(float(sol['e2']))
    na = math.sqrt(float(dot(a, a)))
    q = Fr(round(e / na * 64), 64)
    while True:
        A = tuple(x * q for x in a)
        pts = P + [vadd(v, A) for v in P]
        if len(set(vkey(p) for p in pts)) == len(pts):
            break
        q += Fr(1, 64)
    nP = len(P)
    SH = geom.exact_hull(pts)
    lab = lambda i: (i % nP, i // nP)
    V, E, Fc = len(SH['verts']), len(SH['edges']), len(SH['faces'])
    # P data
    Pedges = [vsub(P[j], P[i]) for i, j, _, _ in H['edges']]
    Pedge_keys = {}
    for k, d in enumerate(Pedges):
        Pedge_keys[vkey(d)] = k
        Pedge_keys[vkey(vneg(d))] = k
    par_edges = [k for k, d in enumerate(Pedges) if parallel(d, a)]
    par_faces = [k for k, N in enumerate(H['normals']) if dot(N, a).is_zero()]
    Pface_sets = {}
    for k, f in enumerate(H['faces']):
        Pface_sets[frozenset(f)] = k
    # edges of S
    ekind = {'P': 0, 'slide': 0, 'merged': 0}
    for i, j, _, _ in SH['edges']:
        w = vsub(pts[j], pts[i])
        if vzero(vsub(w, A)) or vzero(vadd(w, A)):
            ekind['slide'] += 1
        elif parallel(w, a):
            # must be an edge of P parallel to a, plus the slide
            ok = any(vzero(vsub(w, vadd(d, A))) or vzero(vadd(w, vadd(d, A))) or vzero(vsub(w, vsub(d, A))) or vzero(vadd(w, vsub(d, A)))
                     for d in (Pedges[k] for k in par_edges))
            assert ok, 'merged edge not explained'
            ekind['merged'] += 1
        else:
            assert vkey(w) in Pedge_keys, 'edge of S not a translate of an edge of P'
            ekind['P'] += 1
    # faces of S
    faces = []
    rh_kinds = {}
    for f, N in zip(SH['faces'], SH['normals']):
        t = dot(N, a)
        if not t.is_zero():
            sides = set(lab(i)[1] for i in f)
            assert len(sides) == 1
            k = Pface_sets.get(frozenset(lab(i)[0] for i in f))
            assert k is not None, 'end face not a face of P'
            faces.append(dict(kind='kept', n=len(f), type=NGON[len(f)]))
            continue
        pk = [k for k in par_faces if parallel(H['normals'][k], N)]
        if pk:
            n0 = len(H['faces'][pk[0]])
            nm = 0
            for j in range(len(f)):
                w = vsub(pts[f[(j + 1) % len(f)]], pts[f[j]])
                if parallel(w, a) and not (vzero(vsub(w, A)) or vzero(vadd(w, A))):
                    nm += 1
            faces.append(dict(kind='stretched', n=len(f), from_n=n0, long_sides=nm,
                              type=f'{len(f)}-gon from {"an" if NGON[n0][0] in "aeiou" else "a"} {NGON[n0]}' + (f' ({nm} side{"s" if nm > 1 else ""} 2e)' if nm else '')))
            continue
        assert len(f) == 4, 'belt face not a parallelogram'
        ds = [vsub(pts[f[(j + 1) % 4]], pts[f[j]]) for j in range(4)]
        d = next(x for x in ds if not parallel(x, a))
        da = dot(d, a)
        if da.is_zero():
            faces.append(dict(kind='belt', n=4, type='square', cos2='0'))
        else:
            c2 = da * da / (dot(d, d) * dot(a, a))
            ang = math.degrees(math.acos(math.sqrt(float(c2))))
            key = repr(c2)
            rh_kinds[key] = ang
            faces.append(dict(kind='belt', n=4, type=f'rhombus {ang:.2f}/{180 - ang:.2f}', cos2=key))
    # counts
    by_type = {}
    for fc in faces:
        by_type[fc['type']] = by_type.get(fc['type'], 0) + 1
    regular_faced = all(fc['kind'] == 'kept' or fc['type'] == 'square' for fc in faces)
    equal_edged = ekind['merged'] == 0
    # exact regular-faced criterion (README): no face of P parallel to u, no edge parallel, every outline edge perpendicular
    crit = (not par_faces) and (not par_edges) and all(fc['kind'] == 'kept' or fc['cos2'] == '0' for fc in faces if fc['kind'] != 'stretched')
    assert crit == regular_faced
    # symmetry kept, exact
    G = sol['G']
    Gs = [g for g in G if vzero(vsub(matvec(g, a), a)) or vzero(vadd(matvec(g, a), a))]
    Skeys = set(vkey(pts[i]) for i in SH['verts'])
    for g in Gs:
        flip = vzero(vadd(matvec(g, a), a))
        for i in SH['verts']:
            y = matvec(g, pts[i])
            if flip:
                y = vadd(y, A)
            assert vkey(y) in Skeys, 'stabiliser element not a symmetry of S'
    sch, order_ = schoenflies(Gs, a, F)
    # numeric S_e (lambda = e/|a|) cross-check
    lam = mp.sqrt(sol['e2'].val()) / mp.sqrt(dot(a, a).val())
    Xe = [[float(P[i % nP][k].val() + (lam * a[k].val() if i >= nP else 0)) for k in range(3)] for i in range(len(pts))]
    Xe = np.array(Xe)
    hh = ConvexHull(Xe)
    nfe = len(set(tuple(np.round(eq / np.linalg.norm(eq[:3]), 7)) for eq in hh.equations))
    nve = len(hh.vertices)
    cross_ok = (nfe == Fc and nve == V)
    Xs = Xe[SH['verts']]
    # edge lengths of S_e (float) vs exact classes
    edl = sorted(set(round(float(np.linalg.norm(Xe[i] - Xe[j]) / e), 9) for i, j, _, _ in SH['edges']))
    full_sym = sym_count(Xs)
    # known solids
    known = []
    if regular_faced:
        cnt = {}
        for fc in faces:
            cnt[fc['n']] = cnt.get(fc['n'], 0) + 1
        known = match_known(Xs, V, cnt)
    # prism / zonohedron (exact)
    prism = None
    fl = SH['faces']
    if Fc >= 5:
        big = [k for k, f in enumerate(fl) if len(f) != 4]
        if all(len(f) == 4 for f in fl) and Fc == 6:
            prism = 'parallelepiped'
        elif len(big) == 2 and len(fl[big[0]]) == len(fl[big[1]]) == Fc - 2 and V == 2 * (Fc - 2) \
                and parallel(SH['normals'][big[0]], SH['normals'][big[1]]):
            prism = f'prism over a {len(fl[big[0]])}-gon'
    zono = all(len(f) % 2 == 0 and all(vzero(vsub(vadd(pts[f[j]], pts[f[j + len(f) // 2]]), vadd(pts[f[0]], pts[f[len(f) // 2]])))
                                      for j in range(len(f) // 2)) for f in fl)
    res = dict(solid=name, abbr=sol['abbr'], kind=sol['kind'], axis=label['order'], axis_label=label['text'],
               axis_vector=[repr(x) for x in a], axis_float=[float(x) / na for x in a], field=F.name, V=V, E=E, F=Fc, euler=V - E + Fc,
               faces_by_type=by_type, kept=sum(1 for f in faces if f['kind'] == 'kept'),
               stretched=sum(1 for f in faces if f['kind'] == 'stretched'), belt=sum(1 for f in faces if f['kind'] == 'belt'),
               edges_by_kind=ekind, parallel_edges_of_P=len(par_edges), parallel_faces_of_P=len(par_faces),
               equal_edged=equal_edged, regular_faced=regular_faced, elongation=regular_faced,
               symmetry=sch, symmetry_order=order_, full_symmetry_order_numeric=full_sym,
               known=known, prism=prism, zonohedron=zono, float_crosscheck=cross_ok, edge_lengths_float=edl,
               rhombus_cos2={k: v for k, v in rh_kinds.items()},
               slide_q=str(q), corners_float=Xs.round(12).tolist(),
               faces=[[SH['verts'].index(i) for i in f] for f in SH['faces']],
               face_kinds=[fc['kind'] if fc['kind'] != 'kept' else NGON[fc['n']] for fc in faces])
    return res


def main():
    t0 = time.time()
    S = geom.solids()
    order_names = ['tetrahedron', 'cube', 'octahedron', 'dodecahedron', 'icosahedron', 'truncated tetrahedron', 'cuboctahedron',
                   'truncated cube', 'truncated octahedron', 'rhombicuboctahedron', 'truncated cuboctahedron', 'snub cube',
                   'icosidodecahedron', 'truncated dodecahedron', 'truncated icosahedron', 'rhombicosidodecahedron',
                   'truncated icosidodecahedron', 'snub dodecahedron']
    results = []
    for name in order_names:
        sol = S[name]
        F = sol['field']
        H = geom.check_solid(name, sol)
        G = geom.sym_group(sol)
        sol['G'] = G
        check(f'{name}: exact solid ({len(sol["verts"])} corners, {len(H["faces"])} regular faces, one edge length), |Sym| = {len(G)}', True)
        rots = [g for g in G if det3(g) == F.one and not ident(g)]
        lines = []  # [axis vector, order]
        for g in rots:
            ax = rot_axis(g)
            for L in lines:
                if parallel(L[0], ax):
                    L[2] += 1
                    break
            else:
                lines.append([ax, None, 1])
        for L in lines:
            L[1] = L[2] + 1  # rotations about the axis + identity
        # classes of lines under G
        classes = []
        used = [False] * len(lines)
        for i, L in enumerate(lines):
            if used[i]:
                continue
            cls = [i]
            used[i] = True
            for g in G:
                im = matvec(g, L[0])
                for j, M in enumerate(lines):
                    if not used[j] and parallel(M[0], im):
                        used[j] = True
                        cls.append(j)
            classes.append((L, len(cls)))
        classes.sort(key=lambda c: -c[0][1])
        check(f'{name}: rotation axes {[(c[0][1], c[1]) for c in classes]} (order, number of axes)',
              sum((c[0][1] - 1) * c[1] for c in classes) == len(rots))
        for (L, cnt) in classes:
            a = L[0]
            # what each end of the axis passes through
            ends = []
            for sgn in (1, -1):
                d = tuple(x * sgn for x in a)
                what = None
                for v in sol['verts']:
                    if parallel(v, d) and dot(v, d).sign() > 0:
                        what = 'corner'
                for k, N in enumerate(H['normals']):
                    if parallel(N, d) and dot(N, d).sign() > 0:
                        what = NGON[len(H['faces'][k])] + ' centre'
                for i, j, _, _ in H['edges']:
                    m = vadd(sol['verts'][i], sol['verts'][j])
                    if parallel(m, d) and dot(m, d).sign() > 0:
                        what = 'edge midpoint'
                ends.append(what or 'none')
            text = f'{L[1]}-fold ({cnt} axes): {ends[0]} / {ends[1]}'
            r = stretch(name, sol, a, dict(order=L[1], text=text))
            results.append(r)
            say(f'{name:28s} {text:52s} V={r["V"]:3d} E={r["E"]:3d} F={r["F"]:3d} {r["symmetry"]:5s} '
                f'eq-edged={r["equal_edged"]} reg={r["regular_faced"]} {r["faces_by_type"]} known={r["known"]} prism={r["prism"]}')
            check(f'{name} {L[1]}-fold: Euler, float cross-check, edge lengths {r["edge_lengths_float"]}, full symmetry order '
                  f'{r["full_symmetry_order_numeric"]} = stabiliser {r["symmetry_order"]}',
                  r['euler'] == 2 and r['float_crosscheck'] and r['full_symmetry_order_numeric'] == r['symmetry_order']
                  and r['edge_lengths_float'] == ([1.0] if r['equal_edged'] else [1.0, 2.0]))
    # controls
    def find(abbr, order_):
        return [r for r in results if r['abbr'] == abbr and r['axis'] == order_][0]
    c = find('C', 4)
    check('CONTROL cube along a 4-fold axis = 1 x 1 x 2 square prism: 2 squares kept, 4 side squares become 1 x 2 rectangles, '
          '4 edges of length 2e', c['V'] == 8 and c['F'] == 6 and c['prism'] == 'parallelepiped' and c['edges_by_kind']['merged'] == 4
          and c['faces_by_type'] == {'square': 2, '4-gon from a square (2 sides 2e)': 4})
    o = find('O', 4)
    check('CONTROL octahedron along a 4-fold axis = J15 elongated square bipyramid', any('J15' in k and 'NOT' not in k for k in o['known']))
    d = find('D', 2)
    check('CONTROL dodecahedron along a 2-fold axis = DICTO stretched dodecahedron F11: 8 pentagons, 4 hexagons, 2 rectangles '
          '(squares at slide e), 2 edges of length 2e',
          d['faces_by_type'].get('pentagon') == 8 and d['F'] == 14 and d['stretched'] == 4 and d['belt'] == 2
          and d['edges_by_kind']['merged'] == 2 and all(fc == 'square' or 'pentagon' in fc or '6-gon' in fc for fc in d['faces_by_type']))
    check('CONTROL (#49 table) dodecahedron along a 5-fold axis: 12 pentagons + 10 congruent rhombi',
          find('D', 5)['faces_by_type'].get('pentagon') == 12 and len(find('D', 5)['rhombus_cos2']) == 1 and find('D', 5)['belt'] == 10)
    check('CONTROL (#49 table) dodecahedron along a 3-fold axis: 12 pentagons + 12 rhombi, six of them squares',
          find('D', 3)['faces_by_type'].get('pentagon') == 12 and find('D', 3)['faces_by_type'].get('square') == 6 and find('D', 3)['belt'] == 12)
    check('CONTROL (#49 table) icosahedron along a 5-fold axis: 20 triangles + 10 rhombi; 3-fold: 20 triangles + 6 rhombi',
          find('I', 5)['faces_by_type'].get('triangle') == 20 and find('I', 5)['belt'] == 10
          and find('I', 3)['faces_by_type'].get('triangle') == 20 and find('I', 3)['belt'] == 6)
    check('CONTROL tetrahedron along a 3-fold axis = J7 elongated triangular pyramid', any('J7' in k and 'NOT' not in k for k in find('T', 3)['known']))
    json.dump(results, open(os.path.join(OUT, 'stretches.json'), 'w'), indent=1)
    nf_ = sum(1 for c_ in CHECKS if not c_[1])
    say(f'{len(results)} stretches; checks {len(CHECKS) - nf_}/{len(CHECKS)}; {time.time() - t0:.0f} s')
    say('FINAL ok' if nf_ == 0 else 'FINAL FAIL')


if __name__ == '__main__':
    main()
