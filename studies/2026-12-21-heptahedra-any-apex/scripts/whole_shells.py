# Heptahedra angle sequence on WHOLE shells (21 Dec 2026; DICTO's decision 1a: count whole shells as #126 defines them; with Claude (Anthropic)).
# PURPOSE: the 20 Dec terms counted shell n WITHOUT the turned window pieces. #126 (The DICTO Heptahedra): "moved outward by one rule,
# the pieces cover the body's pits and grow in shells whose windows the same pieces, turned, fill exactly". Theorem 7(b) and Theorem 8:
# skin d = "shell d together with the window pieces that come in with shell d": in each cone of a body tetrahedron T = (O, T1, T2, T3),
# with s-coordinates X = O + sum s_i a_i, a_i = (2/3)(T_i - O):
#   build pieces  H(T) + sum n_i a_i, n_i >= 0, sum n_i = d   (the half sum f_i <= 3/2 of the unit cell at n)
#   window pieces H'(T) + sum m_i a_i, sum m_i = d - 1         (H' = point reflection of H in the cell centre: the other half)
# Whole shell 0 = the body. (d+1)^2 pieces per body piece in whole shell d.
# Nodes (reading R1, DICTO's choice): all corners of the pieces of whole shell n; angle = direction of the node's projection on the
# plane through O perpendicular to the axis; term = number of distinct rays; nodes on the axis left out. Exact arithmetic (Q, Q(sqrt5)).
# Coordinates: "3x" = 3 X in the basis T1, T2, T3 = 2 s. Build corner: 2n + o; window corner: 2m + (2,2,2) - o, o in OFFS.
# Usage: python3 whole_shells.py check DCHK      -> exact overlap (SAT) + gap checks of the filled build of depth DCHK, with controls
#        python3 whole_shells.py angles ND NI NC NT NO -> R1 terms (whole shells, and the old build-only terms as a regression)
import os, sys, json, itertools, math, time, random
import numpy as np
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)
mode = sys.argv[1]
W0 = (2, 2, 2)
def corners(kind, c):  # c = 2n (build) or 2m (window) in 3x coords
    if kind == 'H': return [tuple(c[i] + o[i] for i in range(3)) for o in OFFS]
    return [tuple(c[i] + W0[i] - o[i] for i in range(3)) for o in OFFS]
def comps(d):
    return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def setup(nm):
    # ANY-APEX variant (21 Dec 2026): cones from a VERTEX A0 of the solid over every triangle (of #126's face split) whose face
    # does not contain A0; translated so that A0 is the origin (all exact in Q(sqrt5)).
    V, k = exact_vertices(nm); Vf = np.array([vf(v) for v in V]) * k
    def ex(x):
        d = np.linalg.norm(Vf - x, axis=1)
        if d.min() < 1e-9: return V[int(d.argmin())]
        idx = np.where(np.abs(d - d.min()) < 1e-9)[0]
        s_ = (Z, Z, Z)
        for i in idx: s_ = tuple(qadd(a, b) for a, b in zip(s_, V[i]))
        c = tuple((a[0] / len(idx), a[1] / len(idx)) for a in s_); assert np.linalg.norm(vf(c) * k - x) < 1e-9; return c
    Tf = [np.array(T, float) for T in Sf[nm]]
    import os
    i0 = int(np.lexsort(-Vf.T[::-1])[0]); A0f = Vf[i0]; A0 = V[i0]; kind = os.environ.get('APEX', 'corner')
    if kind == 'edge':      # midpoint of an edge at that corner (nearest other corner)
        dd = np.linalg.norm(Vf - A0f, axis=1); dd[i0] = 1e18; j0 = int(dd.argmin())
        from fractions import Fraction as Fr; A0 = tuple((Fr(a[0] + b[0]) / 2, Fr(a[1] + b[1]) / 2) for a, b in zip(V[i0], V[j0])); A0f = (Vf[i0] + Vf[j0]) / 2
    elif kind == 'face':    # centre of a face at that corner: the apex of #126's cone with that corner nearest
        from scipy.spatial import ConvexHull
        h = ConvexHull(Vf); eqs = {}
        for sm, eq in zip(h.simplices, h.equations): eqs.setdefault(tuple(np.round(eq, 6)), set()).update(sm)
        fidx = sorted(next(ix for ix in eqs.values() if i0 in ix))
        A0f = Vf[fidx].mean(0); A0 = ex(A0f)
    tris = []
    for T in Tf:
        t = T[1:]; n = np.cross(t[1] - t[0], t[2] - t[0])
        if abs(np.dot(n, A0f - t[0])) > 1e-7 * np.linalg.norm(n) * np.linalg.norm(t[0]): tris.append(t)
    body = [[tuple(qsub(a, b) for a, b in zip(ex(p_), A0)) for p_ in t] for t in tris]
    L = 1
    for T in body:
        for X in T:
            for c in X: L = math.lcm(L, c[0].denominator, c[1].denominator)
    body = [[tuple((int(c[0] * L), int(c[1] * L)) for c in X) for X in T] for T in body]
    return body, k / L, None
Sf = solids()
# ---------- face structure of the piece (same incidences for H and H', by offset) ----------
FUN = [((1, 0, 0), 0), ((0, 1, 0), 0), ((0, 0, 1), 0), ((-1, 0, 0), -2), ((0, -1, 0), -2), ((0, 0, -1), -2), ((-1, -1, -1), -3)]
FACES = [[j for j, o in enumerate(OFFS) if sum(l * x for l, x in zip(L, o)) == c] for L, c in FUN]
EDGES = [(i, j) for i in range(10) for j in range(i + 1, 10) if sum(1 for F in FACES if i in F and j in F) >= 2]
assert len(EDGES) == 15 and len(FACES) == 7, (len(EDGES), len(FACES))
def world(T, c): return comb(T, c)          # exact Q5 triple (3x scaled world coordinates)
def poly(T, kind, c):
    P = [world(T, x) for x in corners(kind, c)]
    nr = []
    for F in FACES:
        a, b, cc = P[F[0]], P[F[1]], P[F[2]]
        nvec = vcross(vsub(b, a), vsub(cc, a))
        other = next(P[j] for j in range(10) if j not in F)
        if qsign(vdot(nvec, vsub(other, a))) > 0: nvec = tuple(neg(x) for x in nvec)
        nr.append(nvec)
    return P, nr
def fl(P): return np.array([vf(x) for x in P])
def sat_separated(PA, NA, PB, NB, FA, FB, fNA, fNB):
    cands = [(nv, fv) for nv, fv in zip(NA, fNA)] + [(nv, fv) for nv, fv in zip(NB, fNB)]
    for i, j in EDGES:
        ea = vsub(PA[j], PA[i])
        for k2, l in EDGES:
            eb = vsub(PB[l], PB[k2]); nv = vcross(ea, eb); fv = np.cross(FA[j] - FA[i], FB[l] - FB[k2])
            if np.linalg.norm(fv) > 1e-9: cands.append((nv, fv))
    scored = []
    for nv, fv in cands:
        a, b = FA @ fv, FB @ fv; g = max(b.min() - a.max(), a.min() - b.max()) / np.linalg.norm(fv)
        scored.append((g, nv))
    scored.sort(key=lambda z: -z[0])
    for g, nv in scored:
        if g < -1e-7: break
        da = [vdot(nv, x) for x in PA]; db = [vdot(nv, x) for x in PB]
        def mx(L):
            m_ = L[0]
            for x in L[1:]:
                if qsign(qsub(x, m_)) > 0: m_ = x
            return m_
        def mn(L):
            m_ = L[0]
            for x in L[1:]:
                if qsign(qsub(x, m_)) < 0: m_ = x
            return m_
        if qsign(qsub(mn(db), mx(da))) >= 0 or qsign(qsub(mn(da), mx(db))) >= 0: return True
    return False
def inside(P, N, X):
    return all(qsign(qsub(vdot(nv, X), vdot(nv, P[F[0]]))) <= 0 for nv, F in zip(N, FACES))
if mode == 'check':
    D = int(sys.argv[2]); out = {}; allok = True; t0 = time.time()
    for nm in ORDER:
        body, scale, A = setup(nm)
        pieces = []   # (tet index, kind, c, shell)
        for ti, T in enumerate(body):
            for d in range(D + 1):
                for n in comps(d): pieces.append((ti, 'H', tuple(2 * x for x in n), d))
                if d >= 1:
                    for m in comps(d - 1): pieces.append((ti, 'W', tuple(2 * x for x in m), d))
        cnt_ok = all(sum(1 for p in pieces if p[3] == d) == len(body) * (d + 1) ** 2 for d in range(D + 1))
        # (d) of Theorem 7: for centrally symmetric solids H'(T) is a translate of H(-T)
        bsets = {frozenset(T) for T in body}
        def negT(T): return [tuple(neg(c) for c in X) for X in T]
        sym = all(frozenset(negT(T)) in bsets for T in body)
        turned_is_translate = None
        if sym:   # H'(T) = world(T, (2,2,2)) - H(T) = H(-T) + world(T, (2,2,2)): check the corner sets exactly
            turned_is_translate = True
            for T in body:
                Pw = sorted(world(T, x) for x in corners('W', (0, 0, 0)))
                tvec = world(T, (2, 2, 2)); Ph = [world(negT(T), x) for x in corners('H', (0, 0, 0))]
                turned_is_translate &= sorted(tuple(qadd(a, b) for a, b in zip(X, tvec)) for X in Ph) == Pw
        polys = [poly(body[p[0]], p[1], p[2]) for p in pieces]
        F = [fl(P) for P, N in polys]; FN = [fl(N) for P, N in polys]
        lo = np.array([f.min(0) for f in F]); hi = np.array([f.max(0) for f in F])
        span = float(np.abs(hi).max())
        def overlaps_all(idx_list, extra=None):
            bad = []
            L = list(idx_list)
            for ii, i in enumerate(L):
                cand = [j for j in L[ii + 1:] if np.all(lo[j] <= hi[i] + 1e-6 * span) and np.all(lo[i] <= hi[j] + 1e-6 * span)]
                for j in cand:
                    if not sat_separated(polys[i][0], polys[i][1], polys[j][0], polys[j][1], F[i], F[j], FN[i], FN[j]): bad.append((i, j))
            return bad
        # 1. no overlaps: every pair of pieces of the filled build of depth D (all whole shells and the body together)
        bad = overlaps_all(range(len(pieces)))
        print(f"PROGRESS {ORDER.index(nm) / 5 + 0.1:.2f} {nm}: {len(pieces)} pieces, overlapping pairs {len(bad)} t {time.time() - t0:.0f}s", flush=True)
        # also the body tetrahedra (their cones) pairwise disjoint: as tetrahedra via SAT on their 4 corners (padded polys)
        tet_ok = True
        for i in range(len(body)):
            for j in range(i + 1, len(body)):
                Pi = [(Z, Z, Z)] + list(body[i]); Pj = [(Z, Z, Z)] + list(body[j])
                Pi = [tuple((int(c[0]), int(c[1])) for c in X) for X in Pi]; Pj = [tuple((int(c[0]), int(c[1])) for c in X) for X in Pj]
                fi, fj = fl(Pi), fl(Pj); ok = False
                faces4 = list(itertools.combinations(range(4), 3)); eds4 = list(itertools.combinations(range(4), 2))
                cand = [vcross(vsub(P[f[1]], P[f[0]]), vsub(P[f[2]], P[f[0]])) for P in (Pi, Pj) for f in faces4]
                cand += [vcross(vsub(Pi[b], Pi[a]), vsub(Pj[d_], Pj[c_])) for a, b in eds4 for c_, d_ in eds4]
                for nv in cand:
                    if nv == ((0, 0), (0, 0), (0, 0)): continue
                    da = [vdot(nv, x) for x in Pi]; db = [vdot(nv, x) for x in Pj]
                    if all(qsign(qsub(y, x)) >= 0 for x in da for y in db) or all(qsign(qsub(x, y)) >= 0 for x in da for y in db): ok = True; break
                tet_ok &= ok
        # 2. no gap: (i) cell-by-cell in each cone: the region s >= 0, sum s <= D + 1 (= the solid scaled by 2(D+1)/3, Thm 7(c))
        #    is covered by the half cells present (build half at n, window half at m); (ii) world-space exact sample points
        def cover_cells(plist):
            ok = True
            for ti in range(len(body)):
                Hs = {p[2] for p in plist if p[0] == ti and p[1] == 'H'}; Ws = {p[2] for p in plist if p[0] == ti and p[1] == 'W'}
                for dd in range(D + 2):
                    for n in comps(dd):
                        c = tuple(2 * x for x in n); need = D + 1 - dd   # need the part sum f <= need of cell n
                        if need >= 2: ok &= (c in Hs and c in Ws)        # whole cell (sum f <= 3 > 3/2 needs both halves)
                        elif need == 1: ok &= (c in Hs)                       # sum f <= 1 lies in the build half (sum f <= 3/2)
                        # need == 0: a single point, covered by a neighbouring cell
            return ok
        cells_ok = cover_cells(pieces)
        # world sample: exact integer points in the solid scaled by 2(D+1)/3 (3x coords), each must lie in some piece
        outer = []
        for T in body:
            nv = vcross(vsub(T[1], T[0]), vsub(T[2], T[0]))
            if qsign(vdot(nv, T[0])) < 0: nv = tuple(neg(x) for x in nv)
            outer.append((nv, qsc(2 * (D + 1), vdot(nv, T[0]))))
        random.seed(1); Kf = np.vstack([vf(X) for T in body for X in T]) * 2 * (D + 1); bl, bh = Kf.min(0), Kf.max(0)
        npts, miss = 0, 0; tries = 0
        while npts < 1500 and tries < 100000:
            tries += 1
            Xi = tuple((random.randint(int(bl[i]) - 1, int(bh[i]) + 1), 0) for i in range(3))
            def in_cone(T, nv, rhs):
                if qsign(qsub(vdot(nv, Xi), rhs)) > 0: return False
                dT = qsign(vdot(T[0], vcross(T[1], T[2])))
                return all(qsign(vdot(*[Xi if q == r else T[q] for q in range(3)][:1], vcross(*[Xi if q == r else T[q] for q in range(3)][1:]))) * dT >= 0 for r in range(3))
            if not any(in_cone(T, nv, rhs) for T, (nv, rhs) in zip(body, outer)): continue
            npts += 1; xf = np.array([x[0] for x in Xi], float)
            cand = np.where(np.all(lo <= xf + 1e-6 * span, 1) & np.all(xf <= hi + 1e-6 * span, 1))[0]
            if not any(inside(polys[j][0], polys[j][1], Xi) for j in cand): miss += 1
        # CONTROLS (must fail): (a) one window piece of whole shell 1 moved by a_1/2 (3x: +1 in coordinate 1): must overlap;
        # (b) that window piece removed: cells must not be covered, and its centre must be uncovered
        wi = next(i for i, p in enumerate(pieces) if p[1] == 'W' and p[3] == 1)
        ti, _, c, _ = pieces[wi]; c2 = (c[0] + 1, c[1], c[2]); P2, N2 = poly(body[ti], 'W', c2); F2, FN2 = fl(P2), fl(N2)
        ctrl_a = any(not sat_separated(P2, N2, polys[j][0], polys[j][1], F2, F[j], FN2, FN[j]) for j in range(len(pieces)) if j != wi
                     and np.all(lo[j] <= F2.max(0) + 1e-6 * span) and np.all(F2.min(0) <= hi[j] + 1e-6 * span))
        rest = pieces[:wi] + pieces[wi + 1:]
        ctrl_b_cells = not cover_cells(rest)
        Pw = polys[wi][0]; cen = tuple((sum(X[k][0] for X in Pw), sum(X[k][1] for X in Pw)) for k in range(3))  # 10 x centre of corners
        cen_in = [j for j in range(len(pieces)) if j != wi and inside([tuple(qsc(10, x) for x in X) for X in polys[j][0]], polys[j][1], cen)]
        ctrl_b_point = (len(cen_in) == 0)
        ok = cnt_ok and not bad and tet_ok and cells_ok and miss == 0 and ctrl_a and ctrl_b_cells and ctrl_b_point and (turned_is_translate in (None, True))
        allok &= ok
        out[nm] = dict(depth=D, pieces=len(pieces), counts_per_shell_ok=cnt_ok, overlapping_pairs=len(bad), body_tetrahedra_disjoint=tet_ok,
                       cells_cover_scaled_solid=cells_ok, sample_points=npts, sample_points_uncovered=miss,
                       centrally_symmetric=sym, window_piece_is_translated_piece=turned_is_translate,
                       control_moved_filler_overlaps=ctrl_a, control_removed_filler_cells_fail=ctrl_b_cells, control_removed_filler_centre_uncovered=ctrl_b_point, ok=ok)
        print(nm, out[nm], f"t {time.time() - t0:.0f}s", flush=True)
        json.dump(out, open(f'../results/apex_' + os.environ.get('APEX', 'corner') + f'_check_depth{D}.json', 'w'), indent=1)
    print("FINAL ok" if allok else "FINAL FAIL")
if mode == 'angles':
    NM = dict(zip(ORDER, map(int, sys.argv[2:7]))); old = json.load(open('../results/old_R1.json')); res = {}; allok = True; t0 = time.time()
    for nm in ORDER:
        body, scale, A = setup(nm); AA = vdot(A, A)
        assert [list(c) for c in A] == old[nm]['axis_corner']
        best = None
        for T in body:
            for o in OFFS:
                X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
                if qsign(dd) == 0: continue
                if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
        N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
        UV = [[(vdot(X, w), vdot(X, mv)) for X in T] for T in body]
        whole, build, newnodes = [], [], []
        for n in range(NM[nm] + 1):
            kb, kw = set(), set()
            for uv in UV:
                (u1, v1), (u2, v2), (u3, v3) = uv
                def add(S, al, be, ga):
                    u = (al * u1[0] + be * u2[0] + ga * u3[0], al * u1[1] + be * u2[1] + ga * u3[1])
                    v = (al * v1[0] + be * v2[0] + ga * v3[0], al * v1[1] + be * v2[1] + ga * v3[1])
                    if u == (0, 0) and v == (0, 0): return
                    S.add(key(u, v))
                for a, b, c in comps(n):
                    for o in OFFS: add(kb, 2 * a + o[0], 2 * b + o[1], 2 * c + o[2])
                if n >= 1:
                    for a, b, c in comps(n - 1):
                        for o in OFFS: add(kw, 2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2])
            build.append(len(kb)); whole.append(len(kb | kw))
            print(f"PROGRESS {(ORDER.index(nm) + n / (NM[nm] + 1)) / 5:.3f} {nm} shell {n}: whole {whole[-1]} build {build[-1]} t {time.time() - t0:.0f}s", flush=True)
        reg = build == old[nm]['R1'][:len(build)]
        allok &= reg
        res[nm] = dict(whole_R1=whole, build_R1_recomputed=build, regression_equals_20dec=reg)
        print(nm, 'whole', whole[:21], 'regression', reg, flush=True)
        json.dump(res, open('../results/whole_shells_R1.json', 'w'))
    print("FINAL ok" if allok else "FINAL FAIL")
