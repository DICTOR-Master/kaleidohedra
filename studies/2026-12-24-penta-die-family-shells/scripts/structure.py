# Structure of the angle classes of DICTO's heptahedra whole shells on a Penta-die family member, and the same tests on the dodecahedron
# (control). 23 Dec 2026, DICTO's avenue 3; with Claude (Anthropic). Exact integer arithmetic in Z[sqrt5] (pairs (a, b) = a + b sqrt5).
# PURPOSE: prove, for every shell n, which parts of the count are closed, and find every place where two different rays can have the
# same angle (the merges X(n)), by finite exact tests on the cones (no shell is built here):
#  1. axis classes: in each of the six 60-degree sectors round the axis one cone at A and one at -A; their classes coincide only if
#     lambda1/lambda2 is rational (lambda = ratios of the parallel boundary projections). If it is not: AX(n) = 12 Psi(n) + 6 for all n.
#  2. each middle cone: rank of its projected lattice over Q (rank 3: different rays of one cone have different angles unless both lie in
#     the cone's special plane, a plane through the axis), and where that plane meets the cone.
#  3. mirror pieces: where each middle cone meets the three mirror planes through the axis (rational subspaces of the triple space).
#  4. pair test: two rays X = sum T_r P_r (cone j) and X' = sum T'_c P'_c (cone i) with the same angle are coplanar with the axis, so
#     T^t B0 T' = T^t B1 T' = 0, B0 + sqrt5 B1 = [det(A, P_r, P'_c)]. If x B0 + y B1 has no negative entry on the supports (S, S') of T, T'
#     and a positive one there, no such pair has exactly those supports. Every (S, S') left over is listed: "coplanar" (the two faces lie in
#     one plane through the axis; then same side = merge) or "mixed" (a genuine one-parameter family; listed, counted).
#  5. the linear pairs (det(B0 + x B1) = 0 for all x) of the dodecahedron's round 5 (192 ordered pairs there), counted for both solids.
# Usage: structure.py TAG
import sys, os, itertools
from collections import Counter, defaultdict
HERE = os.path.dirname(os.path.abspath(__file__))
TAG = sys.argv[1]
sys.argv = [sys.argv[0], TAG, '0']
exec(open(os.path.join(HERE, 'shells.py')).read().split('# ---------- whole-shell triples')[0])
import sympy
def zvec(X): u, v = vdot(X, w), vdot(X, mv); return (u, v)
def kz(X): u, v = zvec(X); return key(u, v)
def qdiv(x, y): return qmul(x, qinv(y))
def is_rat(x): return x[1] == 0
out = {}
def analyse(name, cones, pts, a_id, ma_id, MK):
    res = {}
    neg3 = lambda X: tuple(neg(c) for c in X)
    # ---- 1. axis sectors ----
    acones = [(ids, [pts[i] for i in ids]) for ids, T in cones if a_id in ids]
    mcones = [(ids, [pts[i] for i in ids]) for ids, T in cones if ma_id in ids]
    lam_irr = True; matched = 0
    for ids, P in acones:
        others = [pts[i] for i in ids if i != a_id]
        kk = {kz(X): X for X in others}
        for ids2, P2 in mcones:
            o2 = [pts[i] for i in ids2 if i != ma_id]
            k2 = {kz(X): X for X in o2}
            if set(k2) == set(kk):
                matched += 1
                lams = []
                for k, X in kk.items():
                    Y = k2[k]; ux, vx = zvec(X); uy, vy = zvec(Y)
                    lam = qdiv(uy, ux) if ux != (0, 0) else qdiv(vy, vx)
                    assert qmul(lam, ux) == uy and qmul(lam, vx) == vy and qsign(lam) > 0
                    lams.append(lam)
                lam_irr &= not is_rat(qdiv(lams[0], lams[1]))
                res.setdefault('lambda_ratio_example', str(qdiv(lams[0], lams[1])))
    res['axis_sectors_matched'] = matched; res['axis_lambda_ratio_irrational'] = lam_irr
    # ---- 2. middle cones: rank and special plane ----
    def r4(X): (u, v) = zvec(X); return [u[0], u[1], v[0], v[1]]
    def s5(vec): return [5 * vec[1], vec[0], 5 * vec[3], vec[2]]      # multiplication by sqrt5 on (u0, u1, v0, v1)
    mids = [(ids, [pts[i] for i in ids]) for ids, T in cones if a_id not in ids and ma_id not in ids]
    ranks = Counter(); spec = Counter(); spec_list = []
    for ids, P in mids:
        Zm = sympy.Matrix([r4(X) for X in P]).T      # 4 x 3
        ranks[Zm.rank()] += 1
        Mbig = sympy.Matrix.hstack(sympy.Matrix([s5(r4(X)) for X in P]).T, -Zm)   # sqrt5 z(t) = z(t')
        ns = Mbig.nullspace()
        Wt = sympy.Matrix.hstack(*[v[:3, :] for v in ns]) if ns else sympy.zeros(3, 0)
        dimW = Wt.rank() if ns else 0
        # does W meet the closed cone t >= 0 away from 0? (W a plane: its normal nrm; meets the open cone iff nrm has entries of both signs;
        # touches only a wall or edge if nrm has a zero entry and no sign change)
        info = dict(dim=dimW)
        if dimW == 2:
            nrm = Wt[:, 0].cross(Wt[:, 1]); nrm = [int(x) for x in (nrm / sympy.gcd(list(nrm)))]
            pos, negs = any(x > 0 for x in nrm), any(x < 0 for x in nrm)
            info['normal'] = nrm; info['meets_open_cone'] = pos and negs
            # its direction class: a rational point of W in the closed cone (if any) projected
            pt = None   # a point of W in the closed cone: on a wall from a sign change of the normal, or a corner where the normal is 0
            if pos and negs:
                i_ = next(k for k in range(3) if nrm[k] > 0); k_ = next(k for k in range(3) if nrm[k] < 0)
                pt = [0, 0, 0]; pt[i_] = -nrm[k_]; pt[k_] = nrm[i_]
            elif 0 in nrm:
                pt = [0, 0, 0]; pt[nrm.index(0)] = 1
            if pt is not None:
                X = comb(P, pt); info['mirror'] = kz(X) in MK
            else: info['mirror'] = None
            spec[(info['meets_open_cone'], info['mirror'], 'regular-face cone' if (name == 'member' and ids[0] < 122) else 'other')] += 1
        spec_list.append(info)
    res['middle_cones'] = len(mids); res['rank_over_Q'] = dict(ranks); res['special_planes (meets open cone, mirror, cone kind)'] = {str(k): v for k, v in spec.items()}
    # ---- 3. mirror pieces of the middle cones ----
    # the three mirror lines: directions of the neighbours of A
    nbr = set()
    for ids, T in cones:
        if a_id in ids[1:]:
            for j in ids[1:]:
                if j != a_id: nbr.add(j)
    mlines = [zvec(pts[j]) for j in nbr]
    pieces = Counter(); piece_list = []
    for ids, P in mids:
        zs = [zvec(X) for X in P]
        for (um, vm) in mlines:
            # u(t) vm - v(t) um = 0 in K: two rational equations in t
            cr = [qsub(qmul(u, vm), qmul(v, um)) for u, v in zs]
            Mq = sympy.Matrix([[c[0] for c in cr], [c[1] for c in cr]])
            ns = Mq.nullspace()
            if not ns: continue
            if len(ns) == 1:
                t = ns[0]; t = t / sympy.gcd(list(t)) if any(t) else t; t = [int(x) for x in t]
                if all(x <= 0 for x in t): t = [-x for x in t]
                if all(x >= 0 for x in t):
                    kd = 'I' if all(t) else ('W' if sum(1 for x in t if x == 0) == 1 else 'V')
                    pieces[('ray', kd)] += 1; piece_list.append(dict(cone=list(ids), ray=t))
            else:
                Wt = sympy.Matrix.hstack(*ns); nrm = Wt[:, 0].cross(Wt[:, 1]); nrm = [int(x) for x in nrm / sympy.gcd(list(nrm))]
                pieces[('plane', 'meets open cone' if (any(x > 0 for x in nrm) and any(x < 0 for x in nrm)) else 'wall or edge')] += 1
                piece_list.append(dict(cone=list(ids), plane_normal=nrm))
    res['mirror_pieces'] = {str(k): v for k, v in pieces.items()}
    res['mirror_piece_list'] = piece_list
    # ---- 4. pair test ----
    AxP = {i: vcross(A, X) for i, X in enumerate(pts)}
    def ent(i, j): x = vdot(AxP[i], pts[j]); return (x[0], x[1])
    def best_dir(E):
        nz = [e for e in E if e != (0, 0)]
        if not nz: return 0
        cands = []
        for b0, b1 in nz: cands += [(-b1, b0), (b1, -b0), (b0, b1)]
        feas = [d for d in cands if all(d[0] * e0 + d[1] * e1 >= 0 for e0, e1 in nz)]
        feas += [(d1[0] + d2[0], d1[1] + d2[1]) for d1, d2 in itertools.combinations(feas, 2)]
        feas = [d for d in feas if d != (0, 0) and all(d[0] * e0 + d[1] * e1 >= 0 for e0, e1 in nz)]
        return max((sum(1 for e0, e1 in nz if d[0] * e0 + d[1] * e1 > 0) for d in feas), default=0)
    def subsets(L): return [c for r in range(1, len(L) + 1) for c in itertools.combinations(L, r)]
    allc = [(ids, a_id in ids or ma_id in ids) for ids, T in cones]
    cleared = 0; resid = Counter(); resid_list = []; lin = 0; quad = 0
    for jx, (ids_j, axj) in enumerate(allc):
        if axj: continue
        for ix, (ids_i, axi) in enumerate(allc):
            if ix == jx: continue
            cols = [c for c in ids_i if c not in (a_id, ma_id)]
            E = {(r, c): ent(r, c) for r in ids_j for c in cols}
            if not axi:
                # linear pair test (round 5): det(B0 + x B1) = 0 for x = 0, 1, 2, 3
                def det3(x):
                    m = [[E[(r, c)][0] + x * E[(r, c)][1] for c in ids_i] for r in ids_j]
                    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
                            + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))
                if all(det3(x) == 0 for x in range(4)): lin += 1
            if best_dir(list(E.values())) == len(E): cleared += 1; continue
            for S in subsets(list(ids_j)):
                for S2 in subsets(cols):
                    if set(S) == set(S2): continue          # the same face of two cones: the same rays, not a merge
                    sub = [E[(r, c)] for r in S for c in S2]
                    if all(e == (0, 0) for e in sub):
                        # coplanar faces: same side iff the keys agree (rays of a face in a plane through the axis share one key)
                        kj = kz(comb([pts[r] for r in S], [1] * len(S))); ki = kz(comb([pts[c] for c in S2], [1] * len(S2)))
                        side = 'same' if kj == ki else 'opposite'
                        mir = kj in MK
                        tag = ('coplanar', side, 'mirror' if mir else 'not mirror', len(S), len(S2))
                        resid[tag] += 1
                        if side == 'same' and not mir: resid_list.append(dict(j=list(ids_j), S=list(S), i=list(ids_i), S2=list(S2), axis_cone_i=axi))
                    elif best_dir(sub) == 0:
                        resid[('mixed', len(S), len(S2), 'axis cone' if axi else 'middle')] += 1
                        if len(resid_list) < 4000: resid_list.append(dict(kind='mixed', j=list(ids_j), S=list(S), i=list(ids_i), S2=list(S2), axis_cone_i=axi))
    # ---- 6. rays of a middle cone with the angle of an axis class (the dodecahedron's families L, S): Q_jk(t) = 0 ----
    import signal, mpmath
    mpmath.mp.dps = 50
    t1, t2, t3 = sympy.symbols('t1 t2 t3'); TT = (t1, t2, t3)
    S5m = mpmath.sqrt(5)
    def kf(x): return mpmath.mpf(x[0]) + mpmath.mpf(x[1]) * S5m
    fam = Counter(); fam_list = []
    for ids_k, axk in allc:
        if not axk: continue
        ck = [c for c in ids_k if c not in (a_id, ma_id)]
        (uC, vC), (uB, vB) = zvec(pts[ck[0]]), zvec(pts[ck[1]])
        Dk = qsub(qmul(uC, vB), qmul(vC, uB))
        for ids_j, axj in allc:
            if axj: continue
            zs = [zvec(pts[r]) for r in ids_j]
            # N1 = u vB - v uB, N2 = uC v - vC u as K-linear forms: rational parts (a) and sqrt5 parts (b)
            N1 = [qsub(qmul(u, vB), qmul(v, uB)) for u, v in zs]; N2 = [qsub(qmul(uC, v), qmul(vC, u)) for u, v in zs]
            a1 = sum(int(c[0]) * x for c, x in zip(N1, TT)); b1 = sum(int(c[1]) * x for c, x in zip(N1, TT))
            a2 = sum(int(c[0]) * x for c, x in zip(N2, TT)); b2 = sum(int(c[1]) * x for c, x in zip(N2, TT))
            Q = sympy.expand(b1 * a2 - a1 * b2)
            if Q == 0: fam[('Q identically 0',)] += 1; continue
            P_ = sympy.Poly(Q, *TT); cont = sympy.gcd_list(P_.coeffs()); Q = sympy.expand(Q / cont)
            fl = sympy.factor_list(Q)[1]
            degs = sorted(sympy.Poly(f, *TT).total_degree() for f, m in fl for _ in range(m))
            # region: t > 0, N1/D > 0, N2/D > 0 (numerical, double precision): grid on the level-1 triangle; does Q change sign inside?
            sD = 1 if kf(Dk) > 0 else -1
            Qf = sympy.lambdify(TT, Q, 'math')
            n1 = [float(kf(c)) for c in N1]; n2 = [float(kf(c)) for c in N2]
            sgn = set(); G = 30
            for i in range(1, G):
                for j in range(1, G - i):
                    t = (i / G, j / G, (G - i - j) / G)
                    if sD * sum(x * y for x, y in zip(n1, t)) > 0 and sD * sum(x * y for x, y in zip(n2, t)) > 0:
                        val = Qf(*t); sgn.add(1 if val > 0 else (-1 if val < 0 else 0))
            region = 'no region' if not sgn else ('Q changes sign or vanishes in the region' if (0 in sgn or len(sgn) > 1) else 'Q of one sign in the region')
            kindq = 'planes' if degs == [1, 1] else ('conic' if degs == [2] else str(degs))
            fam[(kindq, region)] += 1
            if region.startswith('Q changes'): fam_list.append(dict(j=list(ids_j), k=list(ids_k), kind=kindq, Q=str(Q)[:400]))
    res['axis_class_families (Q type, region; region test numerical, double precision, grid 30)'] = {str(k): v for k, v in fam.items()}
    res['axis_class_family_list'] = fam_list
    # ---- distinct mirror pieces (walls, sectors, points) and the point-point coincidences off the mirror planes ----
    walls, points, sectors = set(), set(), set()
    for pc in piece_list:
        ids = pc['cone']
        if 'ray' in pc:
            nzi = [k for k in range(3) if pc['ray'][k]]
            if len(nzi) == 1: points.add(ids[nzi[0]])
        else:
            nrm = pc['plane_normal']; nzn = [k for k in range(3) if nrm[k]]
            if len(nzn) == 1: walls.add(frozenset(ids[k] for k in range(3) if k != nzn[0]))
            elif any(x > 0 for x in nrm) and any(x < 0 for x in nrm): sectors.add((tuple(ids), tuple(nrm)))
    axis_pts = {i for ids, axk in allc if axk for i in ids}
    # points that lie in a mirror plane but only on walls of the pieces above are still points: count all corner/centre points in a mirror plane
    allpts = {i for ids, axk in allc for i in ids}
    mpts = {i for i in allpts if i not in axis_pts and kz(pts[i]) in MK}
    mwalls = {wl for wl in walls if not (wl <= axis_pts and any(set(ids) >= wl for ids, axk in allc if axk))}
    res['mirror_distinct'] = dict(walls=len(mwalls), sectors=len(sectors), points=len(mpts))
    par = {}
    def fnd(x):
        while par.get(x, x) != x: x = par[x]
        return x
    for rr in resid_list:
        if rr.get('kind') == 'mixed' or len(rr['S']) != 1 or len(rr['S2']) != 1: continue
        a_, b_ = fnd(rr['S'][0]), fnd(rr['S2'][0])
        if a_ != b_: par[a_] = b_
    groups = defaultdict(set)
    for x in list(par):
        groups[fnd(x)].add(x)
    for g in list(groups):
        groups[g].add(g)
    vv = 0
    for g, mem in groups.items():
        non = [x for x in mem if x not in axis_pts]; vv += len(non) - 1 + (1 if len(non) < len(mem) else 0)
    res['point_point_classes'] = [sorted(m) for m in groups.values()]; res['point_point_merges'] = vv
    res['ordered_pairs_cleared_whole'] = cleared; res['linear_middle_pairs_ordered'] = lin
    res['residual_patterns'] = {str(k): v for k, v in sorted(resid.items(), key=str)}
    res['residual_same_side_or_mixed'] = resid_list
    return res
out['member_' + TAG] = analyse('member', cones_p, PI, Aid, mAid, MKp)
print('member', {k: v for k, v in out['member_' + TAG].items() if 'list' not in k and k != 'residual_same_side_or_mixed'}, flush=True)
print('  same-side non-mirror coplanar / mixed patterns:', len(out['member_' + TAG]['residual_same_side_or_mixed']), flush=True)
out['dodecahedron'] = analyse('dodecahedron', cones_d, dpts, dA, dmA, MKd)
print('dodecahedron', {k: v for k, v in out['dodecahedron'].items() if 'list' not in k and k != 'residual_same_side_or_mixed'}, flush=True)
print('  same-side non-mirror coplanar / mixed patterns:', len(out['dodecahedron']['residual_same_side_or_mixed']), flush=True)
json.dump(out, open(os.path.join(HERE, f'../results/structure_{TAG}.json'), 'w'), indent=0, default=str)
ok = out['member_' + TAG]['axis_lambda_ratio_irrational'] and out['member_' + TAG]['axis_sectors_matched'] == 6
print("FINAL ok" if ok else "FINAL FAIL")
