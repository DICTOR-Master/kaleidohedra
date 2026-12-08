# DICTO · dictospheres.com — the scaling test (DICTO 9 Dec 2026: "is the heptahedra potentially a useful tool as a scaling medium for non
# uniform shapes"). An irregular rock (hull of 18 random integer points in the ellipsoid with semi-axes 11, 8, 6, seed 20261209), coned from
# its volume centroid O, each face split at the mean of its corners (as #130), each cone cut as in #126 (O kept), grown by the shell rule of
# #126 Theorem 7 to depth 3. All exact (fractions). Controls: the regular tetrahedron (faces not split: #126's T piece) and the cube (face
# centres: #126's C piece), where #126 gives the answers. With Claude (Anthropic).
#  (a) gaps and overlaps on representative sectors (DICTO's sector rule, not complete shells): every pair of pieces (depth <= 3, windows
#      included) has disjoint interiors (exact separating-axis test); random rational points of gauge <= 2(d+1)/3 lie in exactly one piece;
#      negative controls: steps 1/2 instead of 2/3 overlap; points up to gauge (2d+4)/3 are not all covered.
#  (b) kinds per shell (Gram test of rt_hepta_kinds.py, hand by the transposition test of rt_hepta_chirality.py), checked against a second
#      invariant (the squared distances among the 10 corners).
#  (c) the outline: exact gauge range of the build, of the filled build; the hull of the build exactly (qhull facets verified in integers),
#      its volume, the deficit against the scaled solid, the Hausdorff distance (float); the per-cone volume identity of the flat exterior.
#  (d) a shear and a stretch: the build of L(S) is L(build of S), piece for piece, exactly; kinds before and after.
import json, os, pickle, random, sys, time
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
from common import *

t0 = time.time(); ok = True; R = {}
def say(*a): print(*a, flush=True)

def solid(name):
    if name == 'rock': V, F = exact_hull(rock_points()); split = True
    elif name == 'tetra': V, F = exact_hull([tuple(Fr(x) for x in p) for p in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1))]); split = False
    elif name == 'cube': V, F = exact_hull([tuple(Fr(x) for x in p) for p in itertools.product((-1, 1), repeat=3)]); split = True
    return V, F, split

def setup(V, F, split):
    vol, O = volume_centroid(V, F); T = cones(V, F, O, split); return vol, O, T

SHEAR = [[1, Fr(1, 2), Fr(1, 3)], [0, 1, 0], [0, 0, 1]]
STRETCH = [[Fr(5, 2), 0, 0], [0, 1, 0], [0, 0, Fr(3, 5)]]
DMAX = int(os.environ.get("DMAX", 3))      # 3; smaller only for a pilot

# ---------------- (b) kinds per shell ----------------
def kinds(T, d):
    """Kinds among the pieces of shell d (H at level d) and among the windows that come in with shell d (level d - 1)."""
    out = {}
    for lab, lev in (('H', d), ('W', d - 1)):
        if lev < 0: out[lab] = None; continue
        gk, dk, hands = {}, set(), set()
        for t in T:
            P0 = hepta(*t[:4]) if lab == 'H' else flip(t)
            for n in levels(lev):
                v = shift(t, n); P = [add(p, v) for p in P0]
                k, h = gram_key(P); gk.setdefault(k, set()).add(h); dk.add(dist_key(P)); hands.add((k, h))
        out[lab] = {'pieces': len(T) * len(levels(lev)), 'kinds': len(gk), 'kinds_direct': len(hands), 'dist_classes': len(dk),
                    'chiral_kinds': sum(1 for k, hs in gk.items() if 0 not in hs)}
    return out

# ---------------- (a) sectors ----------------
def sector_pieces(Ts, d, step=Fr(2, 3)):
    out = []
    for ci, t in enumerate(Ts):
        for lab, n, P in build(t, d, windows=(step == Fr(2, 3)), step=step): out.append((ci, lab, n, P))
    return out

def check_sector(Ts, d, step=Fr(2, 3), npts=300, seed=1, gauge_hi=None):
    pcs = sector_pieces(Ts, d, step); s = scale_of([p for *_, P in pcs for p in P] + [t[0] for t in Ts])
    I = [(lab, to_int(P, s)) for _, lab, _, P in pcs]; Fs = [faces_of(lab) for lab, _ in I]
    box = [(tuple(min(p[k] for p in P) for k in range(3)), tuple(max(p[k] for p in P) for k in range(3))) for _, P in I]
    pairs = bad = 0
    for i in range(len(I)):
        for j in range(i + 1, len(I)):
            if any(box[i][1][k] <= box[j][0][k] or box[j][1][k] <= box[i][0][k] for k in range(3)): continue
            pairs += 1
            if not disjoint_interiors(I[i][1], Fs[i], I[j][1], Fs[j]): bad += 1
    # points: in each cone, s = (k1, k2, k3)/997 with k_i >= 1 and sum(s) <= lim (lim = d + 1, or the negative-control bound)
    rnd = random.Random(seed); PL = [planes_int(P, F_) for (_, P), F_ in zip(I, Fs)]
    lim = Fr(d + 1) if gauge_hi is None else gauge_hi; cnt = {0: 0, 1: 0, 2: 0}
    for t in Ts:
        a = steps(t)
        for _ in range(npts):
            while True:
                k = [rnd.randint(1, int(lim * 997)) for _ in range(3)]
                if sum(k) <= lim * 997 and all(q % 997 for q in k): break      # s_i never whole: off every box wall
            x = add(t[0], add(add(mul(Fr(k[0], 997), a[0]), mul(Fr(k[1], 997), a[1])), mul(Fr(k[2], 997), a[2])))
            xi = tuple(c * s for c in x); m = 0
            for pl in PL:
                if all(dot(n, xi) <= h for n, h in pl): m += 1
            cnt[min(m, 2)] += 1
    return {'pieces': len(I), 'pairs_tested': pairs, 'overlapping_pairs': bad, 'points': sum(cnt.values()), 'in_none': cnt[0],
            'in_one': cnt[1], 'in_two_or_more': cnt[2]}

# ---------------- (c) outline ----------------
def exact_hull_volume(Pts, O):
    """Hull of exact points: qhull facets, each verified exactly (all points on one side, integer arithmetic), volume exact."""
    s = scale_of(Pts + [O]); I = np.array(to_int(Pts, s), dtype=object); Oi = tuple(int(x * s) for x in O)
    Ff = np.array(I, dtype=float); H = ConvexHull(Ff); vol = 0; nf = 0
    for simp in H.simplices:
        a, b, c = (tuple(I[q]) for q in simp); n = cross(sub(b, a), sub(c, a)); h = dot(n, a)
        if dot(n, Oi) > h: n = mul(-1, n); h = -h; b, c = c, b
        assert dot(n, Oi) < h
        # exact: all points on the inner side. Float filter with a wide margin, exact for the rest.
        nf_ = np.array([float(x) for x in n]); val = Ff @ nf_ - float(h); scale = np.abs(nf_).sum() * np.abs(Ff).max() * 1e-9 + 1e-9
        for q in np.nonzero(val > -scale)[0]: assert dot(n, tuple(I[q])) <= h, 'hull facet not supporting'
        vol += Fr(det3(sub(a, Oi), sub(b, Oi), sub(c, Oi)), 6); nf += 1
    return vol / Fr(s) ** 3, H, Ff / s

def outline(V, F, O, T, vol):
    G = gauge_planes(V, F, O); out = {}
    rin = min(h / np.sqrt(float(dot(n, n))) for n, h in ((n, float(h)) for n, h in G))
    Rout = max(np.sqrt(float(dot(sub(v, O), sub(v, O)))) for v in V)
    tips = None
    for d in range(DMAX + 1):
        lam = Fr(2 * d + 3, 3); B = [P for t in T for lab, n, P in build(t, d, windows=False)]
        W = [P for t in T for lab, n, P in build(t, d) if lab == 'W']
        gB = [gauge(G, O, p) for P in B for p in P]; gW = [gauge(G, O, p) for P in W for p in P]
        pts = sorted({p for P in B for p in P})
        hv, H, Pf = exact_hull_volume(pts, O)
        deficit = lam ** 3 * vol - hv
        # Hausdorff distance between the hull and lam*S = max over the corners X of lam*S of dist(O + lam (X - O), hull) (float)
        eq = H.equations; Of = np.array([float(x) for x in O])
        Hr = ConvexHull(Pf); eq = Hr.equations; Vh_all = Pf[Hr.vertices]
        def dist(p):
            """Distance from p to the hull (float): non-negative least squares over the 60 hull corners nearest p with the weights
            summing to 1 (penalty row), and the lower bound by the farthest violated facet plane."""
            from scipy.optimize import nnls
            Vh = Vh_all[np.argsort(np.linalg.norm(Vh_all - p, axis=1))[:60]]; M = 1e4 * (1 + np.abs(Vh).max())
            w, _ = nnls(np.vstack([Vh.T, M * np.ones(len(Vh))]), np.concatenate([p, [M]]))
            return float(np.linalg.norm(w @ Vh - p)), float(max(0.0, max(eq[:, :3] @ p + eq[:, 3])))
        hd = [dist(Of + float(lam) * (np.array([float(x) for x in v]) - Of)) for v in V]
        H_d = max(h for h, _ in hd); H_lo = max(lo for _, lo in hd)
        # per-cone volume identity of the flat exterior (levels <= d-2 whole boxes, d-1 boxes less a 1/27 tip, d halves, d+1 corners)
        n2 = (d - 1) * d * (d + 1) // 6 if d >= 2 else 0
        ident = n2 * Fr(16, 9) + (d * (d + 1) // 2) * (Fr(16, 9) - Fr(1, 27)) + ((d + 1) * (d + 2) // 2) * Fr(8, 9) + ((d + 2) * (d + 3) // 2) * Fr(1, 27)
        # volumes (#126 Thm 7): build of depth d = (d+1)(d+2)(d+3)/6 bodies, filled build (d+1)(d+2)(2d+3)/6 bodies (1, 5, 14, 30, ...)
        vb = Fr((d + 1) * (d + 2) * (d + 3), 6) * Fr(8, 9) * vol; vf = Fr((d + 1) * (d + 2) * (2 * d + 3), 6) * Fr(8, 9) * vol
        ok_vol = sum(piece_vol(P) for P in B) == vb and sum(piece_vol(P) for P in B + W) == vf
        out[d] = {'lambda': str(lam), 'piece_volumes_sum': ok_vol, 'build_gauge': [str(min(gB)), str(max(gB))], 'window_gauge': [str(min(gW)), str(max(gW))] if gW else None,
                  'build_pieces': len(B), 'window_pieces': len(W),
                  'vol_build': str(vb), 'vol_filled': str(vf),
                  'vol_hull': str(hv), 'hull_share_build': float(vb / hv),
                  'vol_lamS': str(lam ** 3 * vol), 'deficit': str(deficit), 'deficit_over_vol': float(deficit / vol),
                  'hausdorff': H_d, 'hausdorff_lower': H_lo, 'rel_in': H_d / (float(lam) * rin), 'rel_circ': H_d / (float(lam) * Rout),
                  'flat_identity': ident == lam ** 3, 'hull_corners': int(len(H.vertices))}
        # filled build hull (float; for the #126 controls)
        FP = np.array([[float(x) for x in p] for P in B + W for p in P]); out[d]['filled_hull_share'] = float(vf) / ConvexHull(FP).volume
        say(f'    d = {d}: lambda = {lam}; build gauge [{min(gB)}, {max(gB)}], windows [{out[d]["window_gauge"]}]; hull {float(hv):.6f} = '
            f'{float(lam ** 3 * vol):.6f} (lambda^3 vol) - {float(deficit):.6f}; build/hull {out[d]["hull_share_build"]:.4f}, filled/own hull '
            f'{out[d]["filled_hull_share"]:.4f}; Hausdorff(hull, lambda S) = {H_d:.6f} (plane bound {H_lo:.6f}), /(lambda r_in) = '
            f'{out[d]["rel_in"]:.4f}, /(lambda R) = {out[d]["rel_circ"]:.4f}; flat-exterior identity {ident == lam ** 3}; piece volumes sum {ok_vol}  [{time.time() - t0:.0f}s]')
    out['r_in'] = rin; out['R_circ'] = Rout
    return out

def piece_vol(P):
    """Exact volume of a placed piece (H or flip): fan of its faces from its first corner."""
    vol = Fr(0); fs = HF
    for f in fs:
        for q in range(1, len(f) - 1): vol += abs(det3(sub(P[f[0]], P[0]), sub(P[f[q]], P[0]), sub(P[f[q + 1]], P[0]))) / 6
    return vol

def seg_hits_interior(p, q, P, F_):
    """Does the segment [p, q] meet the open interior of the convex piece P? (exact: the open parameter interval of the strict
    inequalities n.x < h is nonempty within [0, 1])"""
    c3 = mean(P); lo, hi = Fr(0), Fr(1)
    for f in F_:
        a, b, c = P[f[0]], P[f[1]], P[f[2]]; n = cross(sub(b, a), sub(c, a)); h = dot(n, a)
        if dot(n, c3) > h: n = mul(-1, n); h = -h
        u, w = dot(n, p) - h, dot(n, sub(q, p))          # n.x(l) - h = u + l w < 0
        if w == 0:
            if u >= 0: return False
        elif w > 0: hi = min(hi, -u / w)
        else: lo = max(lo, -u / w)
    return lo < hi

def channel(t, d):
    """A path in the cone from the window piece of the box at 0 out past the scaled solid that crosses no build piece (depth d, windows
    open): through the boxes 0, e1, e1+e2, e1+e2+e3, e1+e2+e3+e1, ... near their far corners. Returns (path ok, start in window piece at 0,
    end gauge in the cone's coordinates)."""
    a = steps(t); X = lambda s: add(t[0], add(add(mul(s[0], a[0]), mul(s[1], a[1])), mul(s[2], a[2])))
    f9, f1 = Fr(19, 20), Fr(1, 20); cell = [0, 0, 0]; pts = [(Fr(3, 4),) * 3]
    for k in range(d + 1):
        pts.append(tuple(cell[i] + f9 for i in range(3)))                 # far corner region of this box (window half)
        cell[k % 3] += 1
        pts.append(tuple(cell[i] + (f1 if i == k % 3 else f9) for i in range(3)))   # across the face into the next box (window half)
    pts.append(tuple(cell[i] + f9 for i in range(3)))
    B = [(P, faces_of(lab)) for lab, n, P in build(t, d, windows=False)]
    clear = all(not seg_hits_interior(X(pts[i]), X(pts[i + 1]), P, F_) for i in range(len(pts) - 1) for P, F_ in B)
    inside = seg_hits_interior(X(pts[0]), X(pts[0]), flip(t), faces_of('W'))        # the start lies inside the window piece at 0
    return clear and inside, sum(pts[0]), sum(pts[-1]), pts

# ================= run =================
for ni, name in enumerate(('tetra', 'cube', 'rock')):
    say(f'PROGRESS {ni}/3 {name}')
    V, F, split = solid(name); vol, O, T = setup(V, F, split)
    say(f'== {name}: {len(V)} corners, {len(F)} faces {sorted({len(f) for f in F})}, volume {vol}, O = {O}, {len(T)} cones')
    r = {'corners': len(V), 'faces': len(F), 'cones': len(T), 'vol': str(vol), 'O': [str(x) for x in O]}
    # (b)
    K = {d: kinds(T, d) for d in range(DMAX + 1)}; r['kinds'] = K
    for d in range(DMAX + 1):
        h, w = K[d]['H'], K[d]['W']
        say(f'  (b) shell {d}: {h["pieces"]} pieces, {h["kinds"]} kinds ({h["kinds_direct"]} up to direct congruence, {h["chiral_kinds"]} chiral; '
            f'distance classes {h["dist_classes"]})' + (f'; windows {w["pieces"]} pieces, {w["kinds"]} kinds ({w["kinds_direct"]} direct)' if w else ''))
        ok &= h['kinds'] == h['dist_classes'] == K[0]['H']['kinds'] and h['kinds_direct'] == K[0]['H']['kinds_direct']
        if w: ok &= w['kinds'] == K[0]['H']['kinds']
    # windows together with build pieces, up to direct congruence
    allk = set()
    for t in T:
        allk.add(gram_key(hepta(*t[:4]))); allk.add(gram_key(flip(t)))
    r['kinds_with_windows_direct'] = len(allk); say(f'  (b) build + windows: {len(allk)} kinds up to direct congruence')
    if name in ('tetra', 'cube'):
        ok &= K[0]['H']['kinds'] == 1 and K[0]['H']['chiral_kinds'] == 0 and len(T) == (4 if name == 'tetra' else 24)
    # (a) sectors
    deg = {i: sum(1 for t in T if V[i] in t[1:4]) for i in range(len(V))}; X = max(deg, key=lambda i: (deg[i], -i))
    secs = {'vertex': [t for t in T if V[X] in t[1:4]]}
    if name == 'rock':
        far = max(range(len(F)), key=lambda f: min(dot(sub(V[m], V[X]), sub(V[m], V[X])) for m in F[f]))
        secs['face'] = [t for t in T if t[4] == far]                                   # the face farthest from X: its 3 cones
        E = max(((f[q], f[(q + 1) % 3]) for f in F for q in range(3)), key=lambda e: dot(sub(V[e[0]], V[e[1]]), sub(V[e[0]], V[e[1]])))
        two = [fi for fi, f in enumerate(F) if E[0] in f and E[1] in f]; secs['edge'] = [t for t in T if t[4] in two]   # longest edge: 2 faces, 6 cones
        r['sector_choice'] = {'vertex': [str(x) for x in V[X]], 'degree': deg[X] // 2, 'face': far, 'edge': [[str(x) for x in V[e]] for e in E]}
    r['sectors'] = {}
    for sn, Ts in secs.items():
        for d in (DMAX,):
            c = check_sector(Ts, d); r['sectors'][sn] = c
            say(f'  (a) sector {sn} ({len(Ts)} cones), depth {d} with windows: {c}  [{time.time() - t0:.0f}s]')
            ok &= c['overlapping_pairs'] == 0 and c['in_none'] == 0 and c['in_two_or_more'] == 0
    Ts = secs['vertex']
    neg1 = check_sector(Ts, 1, step=Fr(1, 2), npts=0); neg2 = check_sector(Ts, 2, npts=200, gauge_hi=Fr(4))
    r['neg_step_half'] = neg1; r['neg_bound_d_plus_2'] = neg2
    say(f'  (a) negative controls: steps 1/2 (depth 1): {neg1["overlapping_pairs"]} overlapping pairs; depth 2 points up to sum 4 = d + 2: '
        f'{neg2["in_none"]} of {neg2["points"]} in no piece')
    ok &= neg1['overlapping_pairs'] > 0 and neg2['in_none'] > 0
    # (c) the windows are open channels to the outside (depth 3, one cone of the vertex sector, unfilled build)
    clear, s0, s1, path = channel(secs['vertex'][0], DMAX)
    r['channel'] = {'clear': clear, 'start_sum': str(s0), 'end_sum': str(s1), 'boxes': DMAX + 2}
    say(f'  (c) channel: a path from inside the window piece of box 0 (sum s = {s0}, inside the body hexagon at 3/2 + 3/4) to sum s = {s1} '
        f'(outside the scaled solid at {DMAX} + 3/2) crosses no build piece: {clear}')
    ok &= clear and s1 > DMAX + Fr(3, 2)
    say('  (c) outline:'); r['outline'] = outline(V, F, O, T, vol)
    for d in range(DMAX + 1):
        o = r['outline'][d]; lam = Fr(o['lambda'])
        ok &= o['build_gauge'][1] == str(lam) and Fr(o['build_gauge'][0]) == 0 and o['flat_identity'] and o['piece_volumes_sum']
        if d >= 1: ok &= Fr(o['window_gauge'][1]) == Fr(2 * d + 4, 3)
        ok &= o['deficit'] == r['outline'][0]['deficit']           # the vertex tips are the same at every depth (exact)
    if name in ('tetra', 'cube') and DMAX == 3:     # #126: filled builds fill their own hulls to 84.1% (T), 77.4% (C) at three shells
        want = {'tetra': 0.841, 'cube': 0.774}[name]; got = r['outline'][3]['filled_hull_share']
        say(f'  control vs #126: filled build at three shells fills {got:.4f} of its hull (#126: {want})'); ok &= abs(got - want) < 0.0006
        sh = [r['outline'][d]['hull_share_build'] for d in (1, 2, 3)]
        say(f'  control vs #126: build / hull after 1, 2, 3 shells {[round(x, 3) for x in sh]} (#126: about 0.78, 0.70, 0.66)')
    R[name] = r
    # (d) linear maps
    for Ln, L in (('shear', SHEAR), ('stretch', STRETCH)):
        V2, F2 = exact_hull([apply(L, v) for v in V]); vol2, O2, T2 = setup(V2, F2, split)
        same_O = O2 == apply(L, O)
        P1 = {frozenset(apply(L, p) for p in P) for t in T for _, _, P in build(t, DMAX)}
        P2 = {frozenset(P) for t in T2 for _, _, P in build(t, DMAX)}
        K2 = kinds(T2, 0); allk2 = {gram_key(hepta(*t[:4])) for t in T2} | {gram_key(flip(t)) for t in T2}
        r[Ln] = {'O_maps': same_O, 'pieces_equal': P1 == P2, 'pieces': len(P2), 'kinds': K2['H']['kinds'], 'kinds_direct': K2['H']['kinds_direct'],
                 'chiral_kinds': K2['H']['chiral_kinds'], 'with_windows_direct': len(allk2), 'vol_ratio': str(vol2 / vol)}
        say(f'  (d) {Ln}: O maps to O: {same_O}; build of depth {DMAX} with windows = image of the build, piece for piece: {P1 == P2} '
            f'({len(P2)} pieces); kinds {K[0]["H"]["kinds"]} -> {K2["H"]["kinds"]} ({K[0]["H"]["kinds_direct"]} -> {K2["H"]["kinds_direct"]} direct, '
            f'chiral {K[0]["H"]["chiral_kinds"]} -> {K2["H"]["chiral_kinds"]}; with windows {len(allk)} -> {len(allk2)})')
        ok &= same_O and P1 == P2
    if name == 'rock':    # render data: float pieces by depth, and the sheared/stretched builds
        def fl(P): return np.array([[float(x) for x in p] for p in P])
        data = {'V': fl(V), 'F': F, 'O': fl([O])[0], 'cones': [fl(t[:4]) for t in T], 'face_of_cone': [t[4] for t in T],
                'build': [[(ci, lab, n, fl(P)) for ci, t in enumerate(T) for lab, n, P in build(t, d)] for d in range(DMAX + 1)],
                'sector_vertex': V.index(V[X]), 'sector_cones': [ci for ci, t in enumerate(T) if V[X] in t[1:4]]}
        for Ln, L in (('shear', SHEAR), ('stretch', STRETCH)):
            V2, F2 = exact_hull([apply(L, v) for v in V]); vol2, O2, T2 = setup(V2, F2, split)
            data[Ln] = {'V': fl(V2), 'F': F2, 'O': fl([O2])[0],
                        'build': [[(ci, lab, n, fl(P)) for ci, t in enumerate(T2) for lab, n, P in build(t, d)] for d in range(DMAX + 1)]}
        os.makedirs(os.path.join(STUDY, 'renders', 'data'), exist_ok=True)
        pickle.dump(data, open(os.path.join(STUDY, 'renders', 'data', 'rock.pkl'), 'wb'))

def js(o):
    if isinstance(o, dict): return {str(k): js(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)): return [js(v) for v in o]
    if isinstance(o, (np.floating,)): return float(o)
    if isinstance(o, (np.bool_,)): return bool(o)
    return o
json.dump(js(R), open(os.path.join(STUDY, 'logs', 'scaling_results.json'), 'w'), indent=1)
say(f'time {time.time() - t0:.0f}s')
say('FINAL ok' if ok else 'FINAL FAIL')
