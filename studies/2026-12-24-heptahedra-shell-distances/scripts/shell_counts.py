# Heptahedra whole shells: distances, corners, faces (24 Dec 2026; avenue 2 of the avenues map of the 21 Dec study; DICTO proposed
# "explore every possible avenue" of the infinite growth of his heptahedra, #126 The DICTO Heptahedra; with Claude (Anthropic)).
# PURPOSE: new counts of the SAME whole-shell growth as the angle sequence (study 2026-12-21-heptahedra-whole-shells, construction
# of scripts/whole_shells.py, unchanged): for whole shell n of each of the five Platonic builds (D, I, C, T, O):
#   (a) dist[n]    = number of distinct distances from the centre among the corners of the pieces of whole shell n (exact
#                    squared distances in Z or Z[sqrt5]);
#   (b) corners[n] = number of distinct corner positions of whole shell n (a corner shared by several pieces counted once);
#   (c) faces: total piece faces 7 x pieces; per face the part of it lying on a face of another piece of the same shell:
#                    free (none), whole (all of it), part (some); exposed surface of the shell as exact unit-triangle counts per
#                    face-plane class (area = sum count_k * sqrt(Q_k) / 2 in the integer 3x coordinates, Q_k = |cross|^2 exact).
# Whole shell n (as #126 Theorems 7-8): in the cone of each body tetrahedron T = (O, T1, T2, T3), 3x coordinates in the basis
# T1, T2, T3: build pieces at 2(a,b,c), a+b+c = n, corners 2(a,b,c) + o; turned window pieces at 2(a,b,c), a+b+c = n-1, corners
# 2(a,b,c) + (2,2,2) - o; o the ten corner offsets OFFS of the piece {x in [0,2]^3, x1+x2+x3 <= 3}. Whole shell 0 = the body.
# EXACT METHOD: world coordinates are integer pairs (a + b sqrt5) per axis (exact_body of the 20 Dec study, unchanged); corners and
# squared distances are exact integer rows, made unique with numpy on int64 (bounds asserted). Faces: every piece face is a union of
# lattice unit triangles (the face constraints are x_i in {0, 2} and x1+x2+x3 = 3, so every face edge lies on a lattice line
# y = k, z = k or y + z = k); a unit triangle is identified by its exact world centroid (9 x 3x coordinates, integers). Two pieces
# touch over an area exactly where they share unit triangles; no two pieces overlap (checked in the 21 Dec study to depth 3), so a
# unit triangle occurs at most twice (asserted). Exposed surface = the unit triangles that occur once.
# CONTROLS: (1) MUST PASS: the angle terms (reading R1) computed from the corner set of this run equal the 21 Dec study's whole-shell
# terms at every shell computed; (2) MUST PASS: pure-Python exact recount (comb, vdot of the 20 Dec study) of corners and distances
# for n <= NBF equals the numpy counts; (3) MUST FAIL: build pieces only (windows left out) give other corner counts for n >= 1;
# (4) MUST FAIL: one window piece of whole shell 1 removed changes the exposed surface and frees part of a build face.
# Usage: python3 shell_counts.py ND NI NC NT NO [NBF] -> ../results/counts.json
import sys, json, math, time
import numpy as np
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)
NM = dict(zip(ORDER, map(int, sys.argv[1:6]))); NBF = int(sys.argv[6]) if len(sys.argv) > 6 else 5
W0 = (2, 2, 2)
Sf = solids()
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def comps_np(d):
    if d < 0: return np.zeros((0, 3), np.int64)
    return np.array(comps(d), np.int64)
OFF = np.array(OFFS, np.int64)                    # (10, 3)
# ---------- unit triangles of the piece faces (local cell coords x3, so centroids are integers) ----------
def in_piece(p):  # p = 3 x local point (exact integers); piece H = [0,2]^3, sum <= 3
    return all(0 <= c <= 6 for c in p) and sum(p) <= 9
FUN = [((1, 0, 0), 0), ((0, 1, 0), 0), ((0, 0, 1), 0), ((-1, 0, 0), -2), ((0, -1, 0), -2), ((0, 0, -1), -2), ((-1, -1, -1), -3)]
TRI = []   # list of (face index 0..6, plane type 0..3, centroid x3 local)
for fi, (Lf, c) in enumerate(FUN):
    if fi < 6:
        i = fi % 3; j, k = [t for t in range(3) if t != i]; xi = 0 if fi < 3 else 6
        for y in (0, 1):
            for z in (0, 1):
                for cy, cz in ((3 * y + 1, 3 * z + 1), (3 * y + 2, 3 * z + 2)):
                    p = [0, 0, 0]; p[i] = xi; p[j] = cy; p[k] = cz
                    if in_piece(p): TRI.append((fi, i, tuple(p)))
    else:
        hexv = [(0, 1, 2), (1, 0, 2), (2, 0, 1), (2, 1, 0), (1, 2, 0), (0, 2, 1)]
        for t in range(6):
            a, b = hexv[t], hexv[(t + 1) % 6]
            TRI.append((fi, 3, tuple(1 + a[q] + b[q] for q in range(3))))   # 3 x centroid of (1,1,1), a, b
NT_FACE = [sum(1 for t in TRI if t[0] == f) for f in range(7)]
assert NT_FACE == [7, 7, 7, 1, 1, 1, 6], NT_FACE          # 3 pentagons (3.5 cells), 3 triangles, 1 hexagon
TRI_H = np.array([t[2] for t in TRI], np.int64); TRI_W = 6 - TRI_H   # window piece = (2,2,2) - H, centroids reflected
TRI_FACE = np.array([t[0] for t in TRI]); TRI_PT = np.array([t[1] for t in TRI])
# ---------- exact helpers on int64 world rows (x_a, x_b, y_a, y_b, z_a, z_b) ----------
def tmat(T): return np.array([[c for X in [Ti] for comp in X for c in comp] for Ti in T], np.int64)   # (3, 6)
def uniq_rows(A):
    A = np.ascontiguousarray(A)
    v = A.view(np.dtype((np.void, A.dtype.itemsize * A.shape[1]))).ravel()
    _, idx, inv, cnt = np.unique(v, return_index=True, return_inverse=True, return_counts=True)
    return A[idx], inv.ravel(), cnt
def sqnorm(Wr):  # rows of 6 ints -> (a, b) with |X|^2 = a + b sqrt5
    a = Wr[:, 0::2]; b = Wr[:, 1::2]
    return np.stack([(a * a + 5 * b * b).sum(1), (2 * a * b).sum(1)], 1)
def qsign_np(a, b):
    s = np.zeros(len(a), np.int64)
    pos = (a >= 0) & (b >= 0) & ~((a == 0) & (b == 0)); negm = (a <= 0) & (b <= 0) & ~((a == 0) & (b == 0)); mix = ~(pos | negm) & ~((a == 0) & (b == 0))
    s[pos] = 1; s[negm] = -1
    big = a * a > 5 * b * b
    s[mix & big] = np.sign(a[mix & big]); s[mix & ~big] = np.sign(b[mix & ~big])
    return s
def angle_count(Wr, w, m):
    # u = X.w, v = X.m exactly; ray key as key() of the 20 Dec study
    def dot(Wr, V):
        a = Wr[:, 0::2]; b = Wr[:, 1::2]; va = np.array([c[0] for c in V], np.int64); vb = np.array([c[1] for c in V], np.int64)
        return (a * va + 5 * b * vb).sum(1), (a * vb + b * va).sum(1)
    ua, ub = dot(Wr, w); va, vb = dot(Wr, m)
    assert max(np.abs(ua).max(), np.abs(ub).max(), np.abs(va).max(), np.abs(vb).max()) < 2 ** 29   # products below 2^62
    keep = ~((ua == 0) & (ub == 0) & (va == 0) & (vb == 0)); ua, ub, va, vb = ua[keep], ub[keep], va[keep], vb[keep]
    z = (ua == 0) & (ub == 0)
    p = va * ua - 5 * vb * ub; q = vb * ua - va * ub; N = ua * ua - 5 * ub * ub      # v * conj(u), N(u)
    sgn = np.where(N < 0, -1, 1); p, q, N = p * sgn, q * sgn, N * sgn
    g = np.gcd(np.gcd(p, q), N); g[g == 0] = 1
    K = np.stack([qsign_np(ua, ub), p // g, q // g, N // g], 1)
    K[z] = np.stack([np.zeros(z.sum(), np.int64), qsign_np(va[z], vb[z]), np.zeros(z.sum(), np.int64), np.zeros(z.sum(), np.int64)], 1)
    return len(uniq_rows(K)[0])
def setup(nm):
    body, scale, V, k = exact_body(nm, Sf)
    Tf = [np.array(T, float) for T in Sf[nm]]
    cs = np.unique(np.round(np.vstack([T[1:] for T in Tf]), 9), axis=0); R = max(np.linalg.norm(cs, axis=1))
    vtx = [c for c in cs if abs(np.linalg.norm(c) - R) < 1e-9]; Af = np.array(sorted(vtx, key=lambda v: tuple(-v))[0])
    A = next(X for T in body for X in T if np.linalg.norm(vf(X) * scale - Af) < 1e-7)
    AA = vdot(A, A); best = None
    for T in body:
        for o in OFFS:
            X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
            if qsign(dd) == 0: continue
            if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
    N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
    return body, A, w, mv
def shell(TM, n, windows=True, drop=None):
    """corner rows, unit-triangle rows (9 x 3x world), triangle -> (piece, face) index, plane class per triangle, piece count"""
    Cs, Ts, Fs, Ps, npieces = [], [], [], [], 0
    B = comps_np(n); Wn = comps_np(n - 1) if (windows and n >= 1) else comps_np(-1)
    for ci, Tm in enumerate(TM):
        for kind, base in (('H', B), ('W', Wn)):
            if len(base) == 0: continue
            if drop is not None and kind == 'W' and ci == drop[0]:
                base = np.array([r for r in base if tuple(r) != drop[1]], np.int64).reshape(-1, 3)
            lat = (2 * base)[:, None, :] + (OFF if kind == 'H' else (2 - OFF))[None, :, :]      # (P, 10, 3)
            Cs.append(lat.reshape(-1, 3) @ Tm)
            tri = (6 * base)[:, None, :] + (TRI_H if kind == 'H' else TRI_W)[None, :, :]       # (P, 30, 3), 9 x 3x world after @Tm
            Ts.append(tri.reshape(-1, 3) @ Tm)
            pid = npieces + np.repeat(np.arange(len(base)), len(TRI))
            Fs.append(pid * 7 + np.tile(TRI_FACE, len(base))); Ps.append(np.tile(ci * 4 + TRI_PT, len(base)))
            npieces += len(base)
    return np.vstack(Cs), np.vstack(Ts), np.concatenate(Fs), np.concatenate(Ps), npieces
def plane_classes(body):
    # exact Q = |cross|^2 per (cone, plane type): x_i plane spanned by T_j, T_k; hexagon plane by T2 - T1, T3 - T1
    Q = []
    for T in body:
        for i in range(3):
            j, k = [t for t in range(3) if t != i]; cr = vcross(T[j], T[k]); Q.append(vdot(cr, cr))
        cr = vcross(vsub(T[1], T[0]), vsub(T[2], T[0])); Q.append(vdot(cr, cr))
    keys = sorted(set(Q)); return [keys.index(q) for q in Q], keys
t0 = time.time(); old = json.load(open('../results/whole_shells_R1.json')); res = {}; allok = True
for si, nm in enumerate(ORDER):
    body, A, w, mv = setup(nm); TM = [tmat(T) for T in body]
    cls, Qkeys = plane_classes(body); cls = np.array(cls)
    AA = vdot(A, A)
    out = dict(body_pieces=len(body), axis_corner_sq=list(AA), area_classes_Q=[list(q) for q in Qkeys], n=[], pieces=[], corners=[],
               dist=[], angles_R1=[], faces_total=[], faces_free=[], faces_part=[], faces_whole=[], exposed_unit_triangles=[],
               shared_unit_triangle_pairs=[], build_only_corners=[], dist_values_shell=[])
    ok_ang, ok_mult = True, True
    for n in range(NM[nm] + 1):
        C, Tr, Fi, Pc, npc = shell(TM, n)
        assert np.abs(C).max() < 2 ** 20 and np.abs(Tr).max() < 2 ** 40
        Cu = uniq_rows(C)[0]; D2 = uniq_rows(sqnorm(Cu))[0]
        ang = angle_count(Cu, w, mv)
        Tu, inv, cnt = uniq_rows(Tr)
        if cnt.max() > 2: ok_mult = False
        mult = cnt[inv]
        shared_per_face = np.bincount(Fi, weights=(mult == 2), minlength=npc * 7)
        size_per_face = np.bincount(Fi, minlength=npc * 7)
        free = int((shared_per_face == 0).sum()); whole = int((shared_per_face == size_per_face).sum()); part = npc * 7 - free - whole
        exp_cls = np.bincount(cls[Pc[mult == 1]], minlength=len(Qkeys))
        Cb = uniq_rows(shell(TM, n, windows=False)[0])[0]
        a_ok = (n >= len(old[nm]['whole_R1'])) or (ang == old[nm]['whole_R1'][n]); ok_ang &= a_ok
        for key_, val in (('n', n), ('pieces', npc), ('corners', len(Cu)), ('dist', len(D2)), ('angles_R1', ang), ('faces_total', 7 * npc),
                          ('faces_free', free), ('faces_part', part), ('faces_whole', whole), ('exposed_unit_triangles', [int(x) for x in exp_cls]),
                          ('shared_unit_triangle_pairs', int((cnt == 2).sum())), ('build_only_corners', len(Cb))):
            out[key_].append(val)
        if n <= 6: out['dist_values_shell'].append(sorted([list(map(int, r)) for r in D2], key=lambda r: r[0] + r[1] * 5 ** 0.5))
        print(f"PROGRESS {(si + (n + 1) / (NM[nm] + 1)) / 5:.3f} {nm} n {n}: pieces {npc} corners {len(Cu)} dist {len(D2)} angles {ang}"
              f"{'' if a_ok else ' ANGLE MISMATCH'} faces free/part/whole {free}/{part}/{whole} exposed {list(exp_cls)} t {time.time() - t0:.0f}s", flush=True)
    # CONTROL 2: pure-Python exact recount for n <= NBF (as whole_shells.py: corners(kind, c), comb, vdot)
    bf_ok = True
    for n in range(min(NBF, NM[nm]) + 1):
        S = set()
        for T in body:
            for a, b, c in comps(n):
                for o in OFFS: S.add(comb(T, (2 * a + o[0], 2 * b + o[1], 2 * c + o[2])))
            if n >= 1:
                for a, b, c in comps(n - 1):
                    for o in OFFS: S.add(comb(T, (2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2])))
        Dset = {vdot(X, X) for X in S}
        bf_ok &= (len(S) == out['corners'][n]) and (len(Dset) == out['dist'][n])
    # CONTROL 3 (must fail): build only differs from whole shell at n >= 1
    c3_fails = all(out['build_only_corners'][n] != out['corners'][n] for n in range(1, NM[nm] + 1))
    # CONTROL 4 (must fail): remove the window piece at m = (0,0,0) of cone 0 from whole shell 1
    C, Tr, Fi, Pc, npc = shell(TM, 1, drop=(0, (0, 0, 0)))
    Tu, inv, cnt = uniq_rows(Tr); mult = cnt[inv]
    exp4 = np.bincount(cls[Pc[mult == 1]], minlength=len(Qkeys))
    c4_fails = list(exp4) != out['exposed_unit_triangles'][1]
    ok = ok_ang and ok_mult and bf_ok and c3_fails and c4_fails
    allok &= ok
    out['checks'] = dict(angles_equal_21dec=ok_ang, unit_triangle_multiplicity_le_2=ok_mult, python_recount_equal=bf_ok, nbf=NBF,
                         control_build_only_differs=c3_fails, control_removed_window_changes_surface=c4_fails, ok=ok)
    res[nm] = out
    print(nm, out['checks'], flush=True)
    print(' corners', out['corners'][:13]); print(' dist', out['dist'][:13]); print(' free/part/whole', list(zip(out['faces_free'], out['faces_part'], out['faces_whole']))[:6], flush=True)
    json.dump(res, open('../results/counts.json', 'w'))
print("FINAL ok" if allok else "FINAL FAIL")
