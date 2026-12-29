"""Archimedean stretches in general directions (sphere cells, 29 Dec 2026).

Purpose: for each Platonic and Archimedean solid P, every face structure that the stretch S = hull(P u (P + e u)) can have,
over ALL directions u, not only the rotation axes.

Theory. The normal fan of P + [0, u] is the common refinement of the normal fan of P and the great circle u-perp
(Proposition 1 of the README). How that circle meets the fan is fixed by the signs of n_f . u over the faces f of P (an arc of
the fan is crossed iff its two ends have opposite signs, touched iff one end is zero, contained iff both are zero). So the
face structure of S is constant on each cell of the arrangement of the great circles n_f . u = 0 ("u parallel to face f") and
only there can it change. A direction parallel to an edge of P is a vertex of this arrangement (it lies in two face planes).
sphere_cells.py gives every cell of every dimension with an exact sample; cells are taken up to the symmetry group of P
together with u -> -u (S(u) and S(-u) are translates of one another).

Per cell orbit: the face structure read from the signs (kept faces, widened faces, belt parallelograms, merged edges, V, E, F),
then CHECKED against the exact convex hull at the cell's sample (geom.exact_hull); equal-edged or not; the regular-faced
member of the cell if there is one (exact: the direction perpendicular to every outline edge, tested to lie in the cell).
Controls: the 52 axis stretches of results/stretches.json are recovered at the cells that hold the axes; with the rows shifted
the comparison fails.

Space filling (the four solids of Dehn invariant zero; Proposition 2: a stretch has the Dehn invariant of its solid).
 (1) translations: Venkov / McMullen, exact, per cell (it depends on the face structure only);
 (2) any arrangement of congruent copies: the edge-angle test. For a vertex cell (one direction) it is the test of tiling.py.
     For an arc or an open cell the dihedral angles are real-analytic functions of u on the connected cell. If for ONE edge
     E no relation  theta_E + (sum of dihedral angles, repeats allowed) = 2 pi or pi  holds identically on the cell, then
     the directions of the cell for which the stretch can tile lie in a countable union of proper analytic subsets: a set
     of measure zero. A relation that fails at one point of the cell is not an identity; so the script lists all relations
     that hold at the sample u0 (within 1e-9; a larger miss is a proof) and tests each at two further points u1, u2 of the
     cell. This proves "no tiling for almost every direction of the cell"; it does not decide the exceptional directions.
usage: python stretch_cells.py OUTDIR ABBR [ABBR ...]     (one json per solid in OUTDIR/cells/)
       python stretch_cells.py OUTDIR SD:0/6 ... SD:5/6, then SD:merge/6   (a long solid in parts, each run under 5 minutes)
With Claude (Anthropic)."""
import sys, os, json, math, time
from fractions import Fraction as Fr
import mpmath as mp
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom
import sphere_cells as sc

NGON = {3: 'triangle', 4: 'square', 5: 'pentagon', 6: 'hexagon', 8: 'octagon', 10: 'decagon'}
def sg(x): return x.sign()
def parallel(a, b): return vzero(cross(a, b))
def ident(M): return all((M[i][j] - (1 if i == j else 0)).is_zero() for i in range(3) for j in range(3))
def rot_axis(g):
    F = g[0][0].F; tr = g[0][0] + g[1][1] + g[2][2]
    S = [[g[i][j] + g[j][i] - ((tr - 1) if i == j else F.zero) for j in range(3)] for i in range(3)]
    for j in range(3):
        col = (S[0][j], S[1][j], S[2][j])
        if not vzero(col): return col
    raise AssertionError
def fl(v): return [float(x) for x in v]


_FL = {}
def fvec(v):
    if v not in _FL: _FL[v] = tuple(float(x) for x in v)
    return _FL[v]
def sdot(a, b):
    """exact sign of a . b. Filter: the float value decides when it is larger than 1e-9 times the sum of the absolute terms
    (the floats come from 90-digit values, so their relative error is below 1e-15 and the float sum is off by less than
    1e-14 times that sum); otherwise the sign is taken in the number field (zero test exact, sign certified)."""
    fa, fb = fvec(a), fvec(b); t = (fa[0] * fb[0], fa[1] * fb[1], fa[2] * fb[2]); v = t[0] + t[1] + t[2]
    if abs(v) > 1e-9 * (abs(t[0]) + abs(t[1]) + abs(t[2])): return 1 if v > 0 else -1
    return dot(a, b).sign()


def structure_from_signs(H, fs):
    """fs: sign of n_f . u for every face of P. Returns the predicted face structure of the stretch."""
    faces = H['faces']; kept = {}; stretched = {}; belt = merged = 0
    zero_edges = {f: 0 for f in range(len(faces))}
    for i, j, f1, f2 in H['edges']:
        if fs[f1] * fs[f2] < 0: belt += 1
        if fs[f1] == 0 and fs[f2] == 0: merged += 1; zero_edges[f1] += 1; zero_edges[f2] += 1
    for f, lp in enumerate(faces):
        if fs[f] != 0: kept[len(lp)] = kept.get(len(lp), 0) + 1
        else:
            k = (len(lp), len(lp) + 2 - zero_edges[f]); stretched[k] = stretched.get(k, 0) + 1
    inc = {}
    for f, lp in enumerate(faces):
        for v in lp: inc.setdefault(v, []).append(fs[f])
    V = sum(any(s < 0 for s in L) + any(s > 0 for s in L) for L in inc.values())
    Fc = len(faces) + belt
    return dict(kept=kept, stretched=stretched, belt=belt, merged=merged, V=V, E=V + Fc - 2, F=Fc,
                parallel_faces=sum(1 for s in fs if s == 0))


def hull_at(sol, u):
    """exact hull of P and P + q u; q > 0 rational with |q u| near the edge (any q gives the same face structure, Proposition 1)"""
    P = sol['verts']; e = math.sqrt(float(sol['e2'])); nu = math.sqrt(float(dot(u, u)))
    q = max(Fr(e / nu).limit_denominator(4096), Fr(1, 4096)) * Fr(101, 97)
    while True:
        A = tuple(x * q for x in u); pts = P + [vadd(v, A) for v in P]
        if len(set(pts)) == len(pts): break
        q += Fr(1, 4099)
    return pts, geom.exact_hull(pts), A


def hull_structure(sol, u):
    pts, SH, A = hull_at(sol, u)
    kept = {}; par = {}
    for f, N in zip(SH['faces'], SH['normals']):
        d = kept if not dot(N, A).is_zero() else par
        d[len(f)] = d.get(len(f), 0) + 1
    return dict(V=len(SH['verts']), E=len(SH['edges']), F=len(SH['faces']), kept=kept, par=par), pts, SH


def venkov(pts, H):
    F = pts[0][0].F; V = H['verts']; keys = {pts[i] for i in V}
    c2 = tuple(sum((pts[i][k] for i in V), F.zero) * Fr(2, len(V)) for k in range(3))
    central = all(vsub(c2, pts[i]) in keys for i in V); fc = True
    for f in H['faces']:
        fk = {pts[i] for i in f}; cc = tuple(sum((pts[i][k] for i in f), F.zero) * Fr(2, len(f)) for k in range(3))
        if not all(vsub(cc, pts[i]) in fk for i in f): fc = False
    dirs = []
    for i, j, _, _ in H['edges']:
        d = vsub(pts[j], pts[i])
        if not any(parallel(d, x) for x in dirs): dirs.append(d)
    belts = []
    for d in dirs:
        belts.append(sum(1 for f in H['faces'] if any(parallel(vsub(pts[f[(j + 1) % len(f)]], pts[f[j]]), d) for j in range(len(f)))))
    return dict(central=central, faces_central=fc, zones=len(dirs), belts=sorted(belts),
                parallelohedron=central and fc and all(b in (4, 6) for b in belts))


def edge_angles(pts, H):
    """dihedral angle (radians, float from 40 digits) of every edge, keyed by the pair of corner points"""
    mp.mp.dps = 40; out = {}
    for i, j, f1, f2 in H['edges']:
        n1, n2 = H['normals'][f1], H['normals'][f2]
        c = dot(n1, n2).val() / mp.sqrt(dot(n1, n1).val() * dot(n2, n2).val())
        out[(i, j)] = float(mp.pi - mp.acos(c))
    mp.mp.dps = 90
    return out


def completions(th0, start_class, cap=400000):
    """all multisets M of classes with th0[start] + sum(M) = 2 pi or pi (tolerance 1e-9); None if the search is cut off"""
    n = len(th0); order = sorted(range(n), key=lambda i: -th0[i]); out = []; nodes = [0]
    def dfs(oi0, rem, cur, target):
        nodes[0] += 1
        if nodes[0] > cap: raise OverflowError
        if abs(rem) < 1e-9: out.append((target, tuple(cur))); return
        for oi in range(oi0, n):
            i = order[oi]
            if th0[i] <= rem + 1e-9:
                cur.append(i); dfs(oi, rem - th0[i], cur, target); cur.pop()
    try:
        for target in (2 * math.pi, math.pi): dfs(0, target - th0[start_class], [], target)
    except OverflowError: return None
    return out


def angles_at(sol, SH, u):
    """dihedral angles at another point u of the same cell: the faces are the same corner sets (the structure is constant on
    the cell); each face plane is rebuilt exactly from its corners at u, and every corner of the face is checked to lie on it"""
    P = sol['verts']; F = sol['field']; e = math.sqrt(float(sol['e2'])); nu = math.sqrt(float(dot(u, u)))
    q = max(Fr(e / nu).limit_denominator(4096), Fr(1, 4096)) * Fr(101, 97)
    A = tuple(x * q for x in u); pts = P + [vadd(v, A) for v in P]; half = tuple(x * Fr(1, 2) for x in A); normals = []
    for f in SH['faces']:
        p0 = pts[f[0]]; N = cross(vsub(pts[f[1]], p0), vsub(pts[f[2]], p0))
        assert all(dot(N, vsub(pts[i], p0)).is_zero() for i in f), 'face not planar at another point of the cell'
        if dot(N, vsub(p0, half)).sign() < 0: N = vneg(N)
        normals.append(N)
    return edge_angles(pts, dict(edges=SH['edges'], normals=normals))


def angle_verdict(sol, samples):
    """samples: 1 point (vertex cell) or 3 points of one cell. Returns the verdict of the edge-angle test."""
    pts, SH, _ = hull_at(sol, samples[0]); idx = [edge_angles(pts, SH)] + [angles_at(sol, SH, u) for u in samples[1:]]
    keys = sorted(idx[0])
    cls = {}
    for k in keys: cls.setdefault(tuple(round(d[k] * 1e9) for d in idx), []).append(k)
    C = sorted(cls, key=lambda t: -t[0]); th = [[idx[s][cls[c][0]] for c in C] for s in range(len(samples))]
    deg = [round(math.degrees(x), 4) for x in th[0]]
    res = dict(angles_deg_at_sample=deg, classes=len(C))
    witness = None; ident_hits = []; cut = 0
    for c in range(min(len(C), 14)):
        comp = completions(th[0], c)
        if comp is None: cut += 1; continue
        surviving = []
        for target, M in comp:
            if all(abs(th[s][c] + sum(th[s][i] for i in M) - target) < 1e-9 for s in range(1, len(samples))): surviving.append((target, M))
        if not surviving:
            witness = dict(angle_deg=deg[c], relations_at_sample=len(comp)); break
        ident_hits.append(dict(angle_deg=deg[c], relation=[deg[i] for i in surviving[0][1]], target='2pi' if surviving[0][0] > 4 else 'pi'))
    res['witness'] = witness; res['search_cut'] = cut
    if witness is None: res['relations_that_hold_at_all_samples'] = ident_hits[:6]
    return res


def do_solid(abbr, S, rows, outdir, chunk=None, merge=0):
    t0 = time.time(); name = next(n for n, s in S.items() if s['abbr'] == abbr); sol = S[name]; F = sol['field']
    H = geom.check_solid(name, sol); G = geom.sym_group(sol); P = sol['verts']
    nrm = sc.norm_field(sg); circ = []; cidx = {}; fcs = []
    for N in H['normals']:
        k = nrm(N); kn = nrm(vneg(N))
        if k in cidx: fcs.append((cidx[k], 1))
        elif kn in cidx: fcs.append((cidx[kn], -1))
        else: cidx[k] = len(circ); circ.append(k); fcs.append((cidx[k], 1))
    cells = sc.arrangement(circ, sgn=sg, norm=nrm, sdot=sdot)
    acts = []
    for g in G:
        a = []
        for nv in circ:
            w = nrm(matvec(g, nv))
            a.append((cidx[w], 1) if w in cidx else (cidx[nrm(vneg(w))], -1))
        acts.append(a); acts.append([(j, -s) for j, s in a])
    orbs = sc.orbits(cells, acts)
    nv_, na_, nf_ = cells.counts()
    print(f'== {name}: {len(H["faces"])} faces, {len(circ)} great circles, |G| = {len(G)} (x2 with u -> -u); cells: {nv_} vertices, {na_} arcs, {nf_} open; '
          f'orbits: {sum(1 for o in orbs if o["dim"] == 0)} + {sum(1 for o in orbs if o["dim"] == 1)} + {sum(1 for o in orbs if o["dim"] == 2)} [{time.time() - t0:.0f}s]', flush=True)
    by_sign = {}
    for k, o in enumerate(orbs):
        for s in o['members']: by_sign[s] = k
    # rotation axes -> cell orbit
    axes = {}
    for g in G:
        if det3(g) == F.one and not ident(g):
            a = rot_axis(g); k1, k2 = nrm(a), nrm(vneg(a)); key = k1 if k1 in axes else (k2 if k2 in axes else k1)
            axes.setdefault(key, [a, 1]); axes[key][1] += 1
    ax_of_orbit = {}
    for key, (a, order) in axes.items():
        s = tuple(sdot(nv, a) for nv in circ); ax_of_orbit.setdefault(by_sign[s], set()).add(order)
    out = []; ok_all = True
    dehn_zero = abbr in ('C', 'TO', 'TCO', 'TID')
    loaded = {}
    for i in range(merge):
        for k, rec in json.load(open(os.path.join(outdir, 'cells', f'{abbr}.part{i}of{merge}.json'))): loaded[k] = rec
    for k, o in enumerate(orbs):
        if merge:
            assert loaded[k]['sample_exact'] == [repr(x) for x in o['rep']['sample']] and loaded[k]['cells_in_orbit'] == o['size'], 'parts do not belong to this arrangement'
            out.append(loaded[k]); ok_all &= loaded[k]['hull_agrees']; continue
        if chunk and k % chunk[1] != chunk[0]:
            out.append(None); continue
        c = o['rep']; u = c['sample']; fs = [s * c['sign'][i] for i, s in fcs]
        st = structure_from_signs(H, fs); hs, uniq, SH = hull_structure(sol, u)
        par_pred = {}
        for (n0, n1), cnt in st['stretched'].items(): par_pred[n1] = par_pred.get(n1, 0) + cnt
        if st['belt']: par_pred[4] = par_pred.get(4, 0) + st['belt']
        agree = (hs['V'], hs['E'], hs['F']) == (st['V'], st['E'], st['F']) and hs['kept'] == st['kept'] and hs['par'] == par_pred
        ok_all &= agree
        rec = dict(dim=o['dim'], cells_in_orbit=o['size'], stabiliser=o['stab'], sample=fl(u), sample_exact=[repr(x) for x in u],
                   V=st['V'], E=st['E'], F=st['F'], kept={NGON[n]: v for n, v in sorted(st['kept'].items())},
                   widened=[dict(from_n=a, to_n=b, count=v) for (a, b), v in sorted(st['stretched'].items())], belt=st['belt'],
                   edges_2e=st['merged'], faces_parallel=st['parallel_faces'], equal_edged=st['merged'] == 0,
                   hull_agrees=agree, axes=sorted(ax_of_orbit.get(k, [])))
        # regular-faced member: open cell, u perpendicular to every outline edge
        rec['regular_faced_member'] = None
        if o['dim'] == 2:
            ds = [vsub(P[j], P[i]) for i, j, f1, f2 in H['edges'] if fs[f1] * fs[f2] < 0]
            w = None
            for d in ds[1:]:
                if not parallel(ds[0], d): w = cross(ds[0], d); break
            if w is not None and all(dot(d, w).is_zero() for d in ds):
                for cand in (w, vneg(w)):
                    if tuple(sg(dot(nv, cand)) for nv in circ) == c['sign']:
                        ax = [order for key, (a, order) in axes.items() if parallel(a, cand)]
                        rec['regular_faced_member'] = dict(direction=fl(cand), direction_exact=[repr(x) for x in cand], axis_order=ax[0] if ax else None,
                                                           outline_edges=len(ds))
        if dehn_zero:
            vk = venkov(uniq, SH); rec['translation'] = vk
            if vk['parallelohedron']: rec['verdict'] = 'tiles by translations (parallelohedron)'
            else:
                if o['dim'] == 0: samples = [u]
                elif o['dim'] == 1:
                    a, b = c['ends']; samples = [u, vadd(a, tuple(x * 2 for x in b)), vadd(tuple(x * 3 for x in a), b)]
                else:
                    cs = c['corners']; n = len(cs); z = (F.zero,) * 3; u1, u2 = z, z
                    for t, v in enumerate(cs):
                        u1 = vadd(u1, tuple(x * (t + 1) for x in v)); u2 = vadd(u2, tuple(x * ((n - t) ** 2) for x in v))
                    samples = [u, u1, u2]
                    assert all(tuple(sg(dot(nv, s_)) for nv in circ) == c['sign'] for s_ in samples)
                av = angle_verdict(sol, samples); rec['edge_angle'] = av
                if av['witness']:
                    rec['verdict'] = ('no tiling in any arrangement (exact, this direction)' if o['dim'] == 0 else
                                      'no tiling in any arrangement for almost every direction of the cell')
                else: rec['verdict'] = 'edge-angle test passed at the sample' + ('' if o['dim'] == 0 else 's (relations hold at all three points)') + ': undecided'
        out.append(rec)
        print(f'   dim {o["dim"]} x{o["size"]:<4d} V={st["V"]:<3d} E={st["E"]:<3d} F={st["F"]:<3d} kept={st["kept"]} widened={st["stretched"]} belt={st["belt"]} 2e={st["merged"]}'
              f' axes={rec["axes"]} hull={"ok" if agree else "DIFFERS"}' + (f' REGULAR-FACED {rec["regular_faced_member"]["direction"]} axis {rec["regular_faced_member"]["axis_order"]}' if rec['regular_faced_member'] else '')
              + (f' | {rec["verdict"]}' if dehn_zero else '') + f' [{time.time() - t0:.0f}s]', flush=True)
    if chunk:
        json.dump([(k, r) for k, r in enumerate(out) if r is not None], open(os.path.join(outdir, 'cells', f'{abbr}.part{chunk[0]}of{chunk[1]}.json'), 'w'))
        print(f'part {chunk[0]} of {chunk[1]} written [{time.time() - t0:.0f}s]'); return ok_all
    # control: the axis stretches of stretches.json
    ctrl = []; mine = {}
    for k, ords in ax_of_orbit.items():
        for od in ords: mine[od] = out[k]
    sr = [r for r in rows if r['abbr'] == abbr]
    def same(r, m): return (r['V'], r['E'], r['F'], r['kept'], r['stretched'], r['belt'], r['edges_by_kind']['merged']) == \
                           (m['V'], m['E'], m['F'], sum(m['kept'].values()), sum(w['count'] for w in m['widened']), m['belt'], m['edges_2e'])
    for r in sr: ctrl.append(dict(axis=r['axis'], cell_dim=mine[r['axis']]['dim'], recovered=same(r, mine[r['axis']])))
    shifted = sum(1 for t, r in enumerate(sr) if same(sr[(t + 1) % len(sr)], mine[r['axis']]))
    tup = lambda r: (r['V'], r['E'], r['F'], r['kept'], r['stretched'], r['belt'], r['edges_by_kind']['merged'])
    shifted_allowed = sum(1 for t, r in enumerate(sr) if tup(sr[(t + 1) % len(sr)]) == tup(r))    # two axis rows with equal counts
    types = len({(r['dim'], r['V'], r['E'], r['F'], json.dumps(r['kept'], sort_keys=True), json.dumps(r['widened']), r['belt'], r['edges_2e']) for r in out})
    res = dict(solid=name, abbr=abbr, field=F.name, faces=len(H['faces']), circles=len(circ), group_order=len(G), cells=dict(vertices=nv_, arcs=na_, open=nf_),
               orbits=dict(vertices=sum(1 for o in out if o['dim'] == 0), arcs=sum(1 for o in out if o['dim'] == 1), open=sum(1 for o in out if o['dim'] == 2)),
               face_count_types=types, all_hulls_agree=ok_all, control_axes=ctrl, control_shifted_rows_matching=shifted, control_shifted_rows_with_equal_counts=shifted_allowed, cells_list=out,
               seconds=round(time.time() - t0))
    json.dump(res, open(os.path.join(outdir, 'cells', abbr + '.json'), 'w'), indent=1)
    good = ok_all and all(c['recovered'] for c in ctrl) and shifted == shifted_allowed
    print(f'{"PASS" if good else "FAIL"} {name}: {len(out)} cell orbits, {types} face-count types; hull agrees with the sign rule in all: {ok_all}; axis rows recovered: '
          f'{sum(c["recovered"] for c in ctrl)}/{len(ctrl)} (cells of dimension {[c["cell_dim"] for c in ctrl]}); with rows shifted: {shifted} match (must be {shifted_allowed}, the number of neighbouring rows with equal counts) [{time.time() - t0:.0f}s]', flush=True)
    return good


if __name__ == '__main__':
    outdir = sys.argv[1]; os.makedirs(os.path.join(outdir, 'cells'), exist_ok=True)
    S = geom.solids(); rows = json.load(open(os.path.join(outdir, 'stretches.json')))
    allok = True
    for ab in sys.argv[2:]:
        if ':' in ab:                                  # SD:0/4 = part 0 of 4 of the cell orbits; SD:merge/4 = put the parts together
            ab, spec = ab.split(':'); i, n = spec.split('/')
            allok &= do_solid(ab, S, rows, outdir, merge=int(n)) if i == 'merge' else do_solid(ab, S, rows, outdir, chunk=(int(i), int(n)))
        else: allok &= do_solid(ab, S, rows, outdir)
    print('FINAL ok' if allok else 'FINAL FAIL')
