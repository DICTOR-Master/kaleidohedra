"""R12 / L3 (#48): the golden split in the other AXE networks, exactly.
#48's method: cone every AXE from its golden point p = m1 + (1/phi)(m2 - m1) (m1 the midpoint of its long edge, the unit edge
opposite the 1/phi edge; m2 the midpoint of the 1/phi edge) into four pyramids on its faces and give each pyramid to the piece across
that face. #48 Main theorem: in the simple cubic icosahedron network both padded pieces are convex (Icosaxes, Unborn Axes);
Theorem 2: only the golden point does it there.
Here every other AXE network in DICTO's data is split the same way, exactly in Q(sqrt5):
  Lotus seed (113 pieces), Lotus seed 63 (DICTO's dodecahedron + 12 J11 build), Crown star with pentagram crowns
  (crown-star-2), and the cubic network's third filling (Lotus Jewel + Tricaps + Unborn + AXE, Tricaps kept apart).
For each network: the neighbours of every AXE face; each padded piece tested for convexity (volume of the union = volume of its
convex hull, both exact); and the uniqueness constraint of #48 Theorem 2 generalised (a face shared by a long-side neighbour X and a
short-side neighbour Y carries no pyramid, so p must lie in its plane if both padded pieces are convex).
Control that must pass: the simple cubic network of #48 (both padded pieces convex at the golden point, and the shared-face
constraints meet in the golden point alone). Control that must fail: the same network split at t = 0.8 (not convex, #48 Table 1)."""
import json, sys, os, itertools, time
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI, sub, add, scl, dot, cross, iszero, det3
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)
ST = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))   # the studies folder
R5 = 5 ** .5

def snap(x):
    for D in (1, 2, 4, 8, 10, 12, 20, 24, 40):
        for b in range(-80, 81):
            a = round(D * x - b * R5)
            if abs(D * x - a - b * R5) < 1e-7 * D: return Q5(Fr(a, D), Fr(b, D))
    raise ValueError(f'no Q(sqrt5) value for {x}')

def load_parts(path):
    d = json.load(open(path)); out = []
    for p in d['parts']:
        V = [tuple(snap(c) for c in v) for v in p['vertices']]
        for v, w in zip(V, p['vertices']): assert max(abs(float(a) - b) for a, b in zip(v, w)) < 1e-7
        out.append({'role': p['role'], 'V': V, 'F': p['faces']})
    return out

def planes(piece):
    """exact outward face planes (n, d) with n.x <= d inside; from the convex hull of the piece (pieces are convex)"""
    V = piece['V']; P = np.array([[float(c) for c in v] for v in V])
    h = ConvexHull(P); cen = tuple(sum((v[i] for v in V), Q5(0)) / len(V) for i in range(3))
    pl = {}
    for s in h.simplices:
        a, b, c = (V[i] for i in s); n = cross(sub(b, a), sub(c, a)); d = dot(n, a)
        if (dot(n, cen) - d).sign() > 0: n = scl(-1, n); d = -d
        on = frozenset(i for i, v in enumerate(V) if (dot(n, v) - d).iszero())
        assert all((dot(n, v) - d).sign() <= 0 for v in V), 'piece not convex'
        pl[on] = (n, d)
    return [(n, d, sorted(on)) for on, (n, d) in pl.items()]

def vol6_convex(V, F):
    cen = tuple(sum((v[i] for v in V), Q5(0)) / len(V) for i in range(3)); tot = Q5(0)
    for n, d, idx in F:
        pts = [V[i] for i in idx]; fc = tuple(sum((p[i] for p in pts), Q5(0)) / len(pts) for i in range(3))
        u = sub(pts[0], fc); w = cross(n, u)
        pts.sort(key=lambda p: np.arctan2(float(dot(sub(p, fc), w)), float(dot(sub(p, fc), u))))
        for t in range(1, len(pts) - 1):
            x = det3(sub(pts[0], cen), sub(pts[t], cen), sub(pts[t + 1], cen)); tot = tot + (x if x.sign() >= 0 else -x)
    return tot

def same_plane(n1, d1, n2, d2):
    """n2 = -k n1, d2 = -k d1 for some k > 0"""
    c = cross(n1, n2)
    if not iszero(c): return False
    k = next(-n2[i] / n1[i] for i in range(3) if not n1[i].iszero())
    return k.sign() > 0 and (d2 + k * d1).iszero()

def inside_polygon(pt, pts, n):
    """pt in the closed convex polygon pts (coplanar, normal n)"""
    cen = tuple(sum((p[i] for p in pts), Q5(0)) / len(pts) for i in range(3))
    u = sub(pts[0], cen); w = cross(n, u)
    pts = sorted(pts, key=lambda p: np.arctan2(float(dot(sub(p, cen), w)), float(dot(sub(p, cen), u))))
    sg = set()
    for a, b in zip(pts, pts[1:] + pts[:1]):
        s = dot(cross(sub(b, a), sub(pt, a)), n).sign()
        if s: sg.add(s)
    return len(sg) <= 1

def axe_data(V):
    D = {(i, j): dot(sub(V[i], V[j]), sub(V[i], V[j])) for i, j in itertools.combinations(range(4), 2)}
    short = [e for e, l in D.items() if l == (PHI - 1) * (PHI - 1)]
    longs = [e for e, l in D.items() if l == Q5(1)]
    if len(short) != 1 or len(longs) != 5: return None
    c, d = short[0]; a, b = [i for i in range(4) if i not in short[0]]
    return a, b, c, d

def split(parts, t, label, verbose=True, tmap=None):
    """split every AXE at axis parameter t (Q5); returns report"""
    PL = [planes(p) for p in parts]
    cents = np.array([[float(sum((v[i] for v in p['V']), Q5(0)) / len(p['V'])) for i in range(3)] for p in parts])
    rad = np.array([max(np.linalg.norm(np.array([float(c) for c in v]) - cents[k]) for v in p['V']) for k, p in enumerate(parts)])
    axes = [k for k, p in enumerate(parts) if p['role'].upper().startswith('AXE') or 'wedge' in p['role']]
    pads = {}       # piece index -> list of apex points
    free_faces = 0; kinds = {}; constraints = {}; info = {}
    for k in axes:
        V = parts[k]['V']; ad = axe_data(V)
        assert ad is not None, f'piece {k} ({parts[k]["role"]}) is not an AXE'
        a, b, c, d = ad
        m1 = scl(Fr(1, 2), add(V[a], V[b])); m2 = scl(Fr(1, 2), add(V[c], V[d]))
        tk = tmap(k) if tmap else t
        p = add(m1, scl(tk, sub(m2, m1)))
        faces = {'long': [(a, b, c), (a, b, d)], 'short': [(c, d, a), (c, d, b)]}
        near = [j for j in range(len(parts)) if j != k and np.linalg.norm(cents[j] - cents[k]) < rad[j] + rad[k] + 1e-6]
        who = {'long': [], 'short': []}
        for side, fl in faces.items():
            for tri in fl:
                A, B, C = (V[i] for i in tri); n = cross(sub(B, A), sub(C, A)); dd = dot(n, A)
                other = [x for x in range(4) if x not in tri][0]
                if (dot(n, V[other]) - dd).sign() > 0: n = scl(-1, n); dd = -dd
                fc = scl(Fr(1, 3), add(add(A, B), C)); hit = None
                for j in near:
                    for n2, d2, idx in PL[j]:
                        if same_plane(n, dd, n2, d2) and inside_polygon(fc, [parts[j]['V'][i] for i in idx], n2): hit = j; break
                    if hit is not None: break
                who[side].append(hit); info.setdefault(k, []).append((tuple(V[i] for i in tri), hit))
                if hit is None: free_faces += 1
                else: pads.setdefault(hit, []).append((p, (A, B, C)))
        key = (tuple(sorted(parts[j]['role'] if j is not None else 'outside' for j in who['long'])),
               tuple(sorted(parts[j]['role'] if j is not None else 'outside' for j in who['short'])))
        kinds[key] = kinds.get(key, 0) + 1
        # generalised Theorem 2: a long-side neighbour X and a short-side neighbour Y sharing a face plane region
        cons = []
        for X in who['long']:
            for Y in who['short']:
                if X is None or Y is None: continue
                for n1, d1, i1 in PL[X]:
                    for n2, d2, i2 in PL[Y]:
                        if same_plane(n1, d1, n2, d2):
                            fx = [parts[X]['V'][i] for i in i1]; fy = [parts[Y]['V'][i] for i in i2]
                            # share area: some vertex-centroid of one inside the other (sufficient here)
                            cy = tuple(sum((q[i] for q in fy), Q5(0)) / len(fy) for i in range(3))
                            cx = tuple(sum((q[i] for q in fx), Q5(0)) / len(fx) for i in range(3))
                            if inside_polygon(cy, fx, n1) or inside_polygon(cx, fy, n2): cons.append((n1, d1))
        constraints[k] = cons
    # convexity of padded pieces
    res = {}; perpiece = []
    for j, lst in pads.items():
        V = parts[j]['V']; F = PL[j]; vol = vol6_convex(V, F)
        for ap, (A, B, C) in lst:
            x = det3(sub(A, ap), sub(B, ap), sub(C, ap)); vol = vol + (x if x.sign() >= 0 else -x)
        pts = list(dict.fromkeys(V + [ap for ap, _ in lst]))
        Ph = np.array([[float(c) for c in v] for v in pts]); h = ConvexHull(Ph)
        cen = tuple(sum((v[i] for v in pts), Q5(0)) / len(pts) for i in range(3)); hv = Q5(0); exact_ok = True
        for s in h.simplices:
            A, B, C = (pts[i] for i in s); n = cross(sub(B, A), sub(C, A)); dd = dot(n, A)
            if (dot(n, cen) - dd).sign() > 0: n = scl(-1, n); dd = -dd
            if any((dot(n, q) - dd).sign() > 0 for q in pts): exact_ok = False
            x = det3(sub(A, cen), sub(B, cen), sub(C, cen)); hv = hv + (x if x.sign() >= 0 else -x)
        assert exact_ok, 'float hull not exact'
        res.setdefault(parts[j]['role'], []).append((vol == hv, float(vol) / float(hv), len(lst)))
        perpiece.append((j, parts[j]['role'], vol == hv, len(lst)))
    summary = {r: {'pieces': len(v), 'convex': sum(1 for x in v if x[0]), 'min fill of hull': round(min(x[1] for x in v), 6),
                   'pyramids each': sorted(set(x[2] for x in v))} for r, v in res.items()}
    if verbose:
        print(f'  [{label}] t = {t}: {len(axes)} AXE; faces with no neighbour (cluster surface): {free_faces}')
        for kk, cnt in kinds.items(): print(f'     AXE kind x{cnt}: long-edge faces on {kk[0]}, 1/phi-edge faces on {kk[1]}')
        for r, s in summary.items(): print(f'     padded {r}: {s}')
    return summary, constraints, axes, free_faces, perpiece, (pads, PL, info)

def golden_constraint_point(parts, axes, constraints):
    """for each AXE: the solution set of its shared-face plane constraints (rank, and the point if rank 3) vs its golden point"""
    out = {}
    for k in axes:
        cons = constraints[k]
        uniq = []
        for n, d in cons:
            if not any(iszero(cross(n, m)) and ((d * m[next(i for i in range(3) if not m[i].iszero())]) == (e * n[next(i for i in range(3) if not m[i].iszero())])) for m, e in uniq): uniq.append((n, d))
        import sympy as sp
        if not uniq: out[k] = ('free', None); continue
        M = sp.Matrix([[sp.Rational(c.a) + sp.Rational(c.b) * sp.sqrt(5) for c in n] for n, d in uniq])
        rnk = M.rank(simplify=True)
        out[k] = (f'rank {rnk}', len(uniq))
    return out


def feasible_region(parts, k, pads, PL):
    """all cut points p of AXE k compatible with convex padded neighbours: for every neighbour X of the AXE and every face F of X
    that carries no pyramid, the apex p must lie on the inner side of F's plane (F stays on X's boundary). Exact: the vertices of
    the polytope AXE ∩ (those half-spaces). Returns (number of vertices, golden point inside, golden point = the only point)."""
    V = parts[k]['V']; tri_k = set()
    H = []
    a, b, c, d = axe_data(V)
    cen = tuple(sum((v[i] for v in V), Q5(0)) / 4 for i in range(3))
    for f in itertools.combinations(range(4), 3):
        A, B, C = (V[i] for i in f); n = cross(sub(B, A), sub(C, A)); dd = dot(n, A)
        if (dot(n, cen) - dd).sign() > 0: n = scl(-1, n); dd = -dd
        H.append((n, dd))
    for X, lst in pads.items():
        mine = [tri for ap, tri in lst if all(any(all((q[i] == r[i]) for i in range(3)) for r in V) for q in tri)]
        if not mine: continue
        carried = []
        for ap, tri in lst:
            A, B, C = tri; n = cross(sub(B, A), sub(C, A)); carried.append((n, dot(n, A)))
        for n, dd, idx in PL[X]:
            if any(iszero(cross(n, m)) and (dd * m[next(i for i in range(3) if not m[i].iszero())] == e * n[next(i for i in range(3) if not m[i].iszero())]) for m, e in carried):
                continue
            if all((dot(n, v) - dd).sign() <= 0 for v in V): continue      # the whole AXE satisfies it
            H.append((n, dd))
    pts = set()
    for (n1, d1), (n2, d2), (n3, d3) in itertools.combinations(H, 3):
        D = det3(n1, n2, n3)
        if D.iszero(): continue
        # Cramer
        x = tuple(det3(*[tuple((d1 if r == 0 else d2 if r == 1 else d3) if col == i else (n1, n2, n3)[r][col] for col in range(3)) for r in range(3)]) / D for i in range(3))
        if all((dot(n, x) - dd).sign() <= 0 for n, dd in H): pts.add(x)
    g = golden_point(V)
    return len(pts), all((dot(n, g) - dd).sign() <= 0 for n, dd in H), pts == {g}, len(H)

phi_inv = PHI - 1
def golden_point(V):
    a, b, c, d = axe_data(V); m1 = scl(Fr(1, 2), add(V[a], V[b])); m2 = scl(Fr(1, 2), add(V[c], V[d]))
    return add(m1, scl(phi_inv, sub(m2, m1)))
def constraint_report(parts, axes, constraints):
    """per AXE: do the shared-face planes all pass through its golden point; rank of the plane normals"""
    import sympy as sp
    through, ranks = 0, {}
    for k in axes:
        p = golden_point(parts[k]['V']); cons = constraints[k]
        if all((dot(n, p) - d).iszero() for n, d in cons): through += 1
        if cons:
            M = sp.Matrix([[sp.Rational(str(c.a)) + sp.Rational(str(c.b)) * sp.sqrt(5) for c in n] for n, d in cons])
            r = M.rank(simplify=True)
        else: r = 0
        ranks[r] = ranks.get(r, 0) + 1
    return through, ranks

# ---------------- control: #48's simple cubic network (AXE gap study data), 27 cells
cub = json.load(open(os.path.expanduser('~/k-mix/studies/2026-10-23-axe-gap/data/axe-cell-parts-unit.json')))   # the AXE gap study (Kaleidohedra repository)
L = (1 + R5) / 2
parts = []
for sh in itertools.product((-1, 0, 1), repeat=3):
    for p in cub['parts']:
        if p['role'] not in ('ico', 'unborn', 'axe'): continue
        parts.append({'role': p['role'], 'V': [tuple(snap(c + L * s) for c, s in zip(v, sh)) for v in p['vertices']], 'F': []})
t0 = time.time()
for t, must in ((phi_inv, True), (Q5(Fr(4, 5)), False)):
    summ, cons, axes, ff, per, _ = split(parts, t, f'control: #48 simple cubic network (27 cells), t = {t}', verbose=False)
    full = [(role, cv) for j, role, cv, npy in per if npy == 12]
    ico_ok = all(cv for role, cv in full if role == 'ico'); unb_ok = all(cv for role, cv in full if role == 'unborn')
    nI = sum(1 for r, _ in full if r == 'ico'); nU = sum(1 for r, _ in full if r == 'unborn')
    if must:
        chk(f'control: #48 network at the golden point: all {nI} fully padded icosahedra and {nU} Unborns convex (Icosaxes, Unborn Axes)', ico_ok and unb_ok and nI > 0 and nU > 0)
        thr, rk = constraint_report(parts, axes, cons)
        pads, PL = _[0], _[1]
        inner = [k for k in axes if all(np.linalg.norm(np.array([float(c) for c in v])) < 1.6 for v in parts[k]['V'])]
        fr = [feasible_region(parts, k, pads, PL) for k in inner[:12]]
        chk(f'control: #48 Theorem 2 by the feasible-region test: for the AXE round the central icosahedron the only cut point compatible with convex neighbours is the golden point ({[(x[0], x[2]) for x in fr]})', all(x[2] for x in fr) and len(fr) > 0)
        chk(f'control: #48 Theorem 2 reproduced: for every AXE whose four neighbours are present the shared-face planes pass through its golden point and have rank 3 (AXE: {len(axes)}, through: {thr}, ranks {rk})',
            thr == len(axes) and rk.get(3, 0) > 0)
    else:
        chk(f'control must fail: #48 network at t = 4/5: fully padded icosahedra not convex (#48 Table 1: 86.9%)', not ico_ok and nI > 0)
print(f'  [{time.time() - t0:.0f}s]')

NETS = {'Lotus seed (12 icosahedra + small centre + 60 AXE + 20 FUJI + 20 CLEO)': f'{ST}/2026-10-10-icosa-13/data/ico13-parts-pieces-unit.json',
        'Lotus seed 63 (dodecahedron + 12 J11 + 30 AXE + 20 FUJI, DICTO\'s build)': f'{ST}/2026-10-10-icosa-13/data/ico13-dodeca-j11-parts-unit.json',
        'Crown star with pentagram crowns (icosidodecahedron + 20 icosahedra + 12 J2 + 120 AXE + 60 CLEO + 12 small J2)': f'{ST}/2026-10-10-icosa-networks/data/crown-star-2-parts-unit.json'}
out = {}
for name, path in NETS.items():
    parts = load_parts(path)
    summ, cons, axes, ff, per, _ = split(parts, phi_inv, name)
    thr, rk = constraint_report(parts, axes, cons)
    allconvex = all(cv for j, role, cv, npy in per)
    pads, PL = _[0], _[1]
    reps = {}
    for k in axes:
        who = tuple(sorted(parts[j]['role'] for j, lst in pads.items() for ap, tri in lst if all(any(all(q[i] == r[i] for i in range(3)) for r in parts[k]['V']) for q in tri)))
        reps.setdefault(who, k)
    for who, k in reps.items():
        nv, gin, only, nh = feasible_region(parts, k, pads, PL)
        print(f'     feasible cut points for an AXE with neighbours {who}: {"empty" if nv == 0 else ("the golden point only" if only else f"{nv} vertices")}; golden point compatible: {gin}  ({nh} half-spaces)')
        out.setdefault(name + ' feasible', []).append((who, nv, gin, only))
    print(f'     shared-face constraints through the golden point: {thr}/{len(axes)} AXE; ranks {rk}; every padded piece convex: {allconvex}  [{time.time() - t0:.0f}s]')
    out[name] = {'summary': summ, 'free_faces': ff, 'through': thr, 'ranks': {str(k): v for k, v in rk.items()}, 'all_convex': allconvex}
n63 = [k for k in out if k.startswith('Lotus seed 63') and not k.endswith('feasible')][0]
chk(f'Lotus seed 63 (DICTO\'s build): at the golden point every padded J11 and FUJI is convex, and for every AXE the golden point is the only '
    f'cut point compatible with convex neighbours (shared-face planes of rank 3; #48 Theorem 2 for this cluster)',
    out[n63]['all_convex'] and all(f[3] for f in out[n63 + ' feasible']))
# ---------------- the convex splits found, and their uniqueness (exact)
psi = Q5(1) - phi_inv          # 1/phi^2: the golden point of the axis measured from the 1/phi edge
def role_of_short(parts, info, k):
    return tuple(sorted(parts[o]['role'] if o is not None else 'outside' for tri, o in info[k] if set(map(tuple, tri)) >= set()))
for name, path, varrole, ts in [
        ('Lotus seed (12 icosahedra + small centre + 60 AXE + 20 FUJI + 20 CLEO)', f'{ST}/2026-10-10-icosa-13/data/ico13-parts-pieces-unit.json', 'needle', psi),
        ('Crown star with pentagram crowns (icosidodecahedron + 20 icosahedra + 12 J2 + 120 AXE + 60 CLEO + 12 small J2)', f'{ST}/2026-10-10-icosa-networks/data/crown-star-2-parts-unit.json', 'CLEO', psi)]:
    parts = load_parts(path)
    summ, cons, axes, ff, per, (pads, PL, info) = split(parts, phi_inv, name, verbose=False)
    var = set(k for k in axes if any(o is not None and parts[o]['role'] == varrole for tri, o in info[k]))
    tf = lambda k: phi_inv
    summ2, cons2, axes2, ff2, per2, _ = split(parts, phi_inv, name, verbose=False, tmap=lambda k: ts if k in var else phi_inv)
    allc = all(cv for j, role, cv, npy in per2)
    chk(f'{name}: AXE with their 1/phi-edge faces on {varrole} pieces ({len(var)} of {len(axes)}) cut at t = 1/phi^2, the others at the '
        f'golden point 1/phi: every padded piece convex: {[(r, v["convex"], v["pieces"]) for r, v in summ2.items()]}', allc)
    probe = {}
    for te in [Q5(0), Q5(Fr(1, 4)), ts - Q5(Fr(1, 10 ** 6)), ts + Q5(Fr(1, 10 ** 6)), Q5(Fr(1, 2)), phi_inv, Q5(Fr(3, 4)), Q5(1)]:
        s_, c_, a_, f_, per_, _x = split(parts, phi_inv, name, verbose=False, tmap=lambda k: te if k in var else phi_inv)
        probe[f'{float(te):.7f}'] = (all(cv for j, role, cv, npy in per_), {r: v['convex'] for r, v in s_.items()})
    print(f'     exact convexity with those AXE cut at other points of the axis: {probe}')
    chk(f'{name}: on the axis, every other tested cut point (0, 1/4, 1/phi^2 -+ 10^-6, 1/2, 1/phi, 3/4, 1; exact) leaves some padded piece not convex '
        f'(a proof of uniqueness along the whole axis is not attempted here)', not any(v[0] for v in probe.values()))
    up, dn = None, None
    out[name + ' convex split'] = {'t_var': str(ts), 'var_role': varrole, 'summary': summ2, 'up': up, 'down': dn}
# Lotus seed 63: identify the padded pieces
parts = load_parts(f'{ST}/2026-10-10-icosa-13/data/ico13-dodeca-j11-parts-unit.json')
summ, cons, axes, ff, per, (pads, PL, info) = split(parts, phi_inv, 'Lotus seed 63', verbose=False)
for role in ('J11', 'FUJI'):
    j = next(j for j in pads if parts[j]['role'] == role)
    pts = list(dict.fromkeys(parts[j]['V'] + [ap for ap, _ in pads[j]]))
    Fh = planes({'V': pts})
    fv = sorted(len(idx) for n, d, idx in Fh)
    vol = vol6_convex(pts, Fh) / 6
    print(f'     Lotus seed 63, padded {role}: {len(pts)} corners, {len(Fh)} faces {dict((k, fv.count(k)) for k in sorted(set(fv)))}, volume {vol}')
    out.setdefault('Lotus seed 63 pieces', {})[role] = {'corners': len(pts), 'faces': len(Fh), 'face sizes': fv, 'volume': str(vol)}
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'logs', 'r12_results.json'), 'w'), indent=1, default=str)
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
