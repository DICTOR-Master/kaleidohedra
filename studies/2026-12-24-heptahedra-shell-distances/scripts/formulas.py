# Heptahedra whole shells: formulas for the counts of shell_counts.py (24 Dec 2026; avenue 2; DICTO proposed exploring every avenue of
# the infinite growth of his heptahedra, #126; with Claude (Anthropic)).
# PURPOSE: check the proved closed forms (corners, faces, exposed surface; proofs in results/distances.md) against EVERY computed term,
# with must-fail controls, and test the distance counts for quasi-polynomial forms out of sample (fit on n = 0..40, predict 41..).
# Input ../results/counts.json; output ../results/formulas.json. Exact arithmetic (Fraction, integers; sympy for the area radicals).
import json, itertools, math
from fractions import Fraction as Fr
import numpy as np
import sympy as sp
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
import sys; sys.argv = ['x']; exec(src)
Sf = solids(); R = json.load(open('../results/counts.json')); out = {}; allok = True
def qp_fit(seq, p, deg, nfit):
    """quasi-polynomial of period p, degree deg, interpolated exactly on the first deg+1 terms of each class among n < nfit"""
    polys = {}
    for r in range(p):
        pts = [(n, seq[n]) for n in range(r, nfit, p)]
        if len(pts) < deg + 1: return None
        xs = pts[:deg + 1]
        # Lagrange interpolation, exact
        def f(x, xs=xs):
            s = Fr(0)
            for i, (xi, yi) in enumerate(xs):
                t = Fr(yi)
                for j, (xj, _) in enumerate(xs):
                    if j != i: t *= Fr(x - xj, xi - xj)
                s += t
            return s
        polys[r] = f
    return lambda n: polys[n % p](n)
def qp_test(seq, start, nfit, deg=2, pmax=None):
    """best period: in-sample misses on start..nfit-1, then out-of-sample misses on nfit..end"""
    s = seq[start:]; best = None
    if pmax is None: pmax = (nfit - start) // (deg + 2)   # at least one in-sample check per residue class
    for p in range(1, pmax + 1):
        f = qp_fit(s, p, deg, nfit - start)
        if f is None: continue
        ins = sum(1 for n in range(nfit - start) if f(n) != s[n]); oos = sum(1 for n in range(nfit - start, len(s)) if f(n) != s[n])
        if best is None or (ins, oos) < best[1:3]: best = (p, ins, oos)
    return dict(period=best[0], in_sample_misses=best[1], out_of_sample_misses=best[2], out_of_sample_terms=len(s) - (nfit - start))
for nm in ORDER:
    if nm not in R: allok = False; continue
    d = R[nm]; c = d['body_pieces']; N = len(d['n'])
    body, scale, V, k = exact_body(nm, Sf)
    rays = {X for T in body for X in T}; r = len(rays)
    # ---- (b) corners: c (9 n^2 + 15 n + 5) / 2 + 2 r for n >= 1; 3 c + r + 1 for n = 0
    fb = lambda n: 3 * c + r + 1 if n == 0 else Fr(c * (9 * n * n + 15 * n + 5), 2) + 2 * r
    ok_b = all(fb(n) == d['corners'][n] for n in range(N))
    ctrl_b = sum(1 for n in range(N) if fb(n) + (1 if n else 0) != d['corners'][n]) >= N - 1     # r off by a half: must fail
    # ---- (c) faces per body piece: free 4n^2+5n+4, part 3n(n+1), whole 3(2n+1)
    ok_c = all(d['faces_free'][n] == c * (4 * n * n + 5 * n + 4) and d['faces_part'][n] == 3 * c * n * (n + 1) and
               d['faces_whole'][n] == 3 * c * (2 * n + 1) and d['faces_total'][n] == 7 * c * (n + 1) ** 2 for n in range(N))
    ctrl_c = sum(1 for n in range(N) if d['faces_free'][n] == c * (4 * n * n + 5 * n + 5)) == 0
    # ---- exposed surface: unit triangles per plane class = (2n^2+2n+1) X_k + 6 (n+1)^2 H_k
    Q = []
    for T in body:
        for i in range(3):
            j, kk = [t for t in range(3) if t != i]; cr = vcross(T[j], T[kk]); Q.append(('x', vdot(cr, cr)))
        cr = vcross(vsub(T[1], T[0]), vsub(T[2], T[0])); Q.append(('h', vdot(cr, cr)))
    keys = sorted({q for _, q in Q}); assert [list(q) for q in keys] == d['area_classes_Q']
    X = [sum(1 for t, q in Q if t == 'x' and q == kq) for kq in keys]; H = [sum(1 for t, q in Q if t == 'h' and q == kq) for kq in keys]
    fe = lambda n: [(2 * n * n + 2 * n + 1) * X[i] + 6 * (n + 1) ** 2 * H[i] for i in range(len(keys))]
    ok_e = all(fe(n) == d['exposed_unit_triangles'][n] for n in range(N))
    ctrl_e = sum(1 for n in range(N) if [(2 * n * n + 2 * n) * X[i] + 6 * (n + 1) ** 2 * H[i] for i in range(len(keys))] == d['exposed_unit_triangles'][n]) == 0
    # exact area in units of the edge length: S(n)/e^2 = sum_k count_k sqrt(Q_k) / (2 * 9 * e^2)
    vmax = max(qf(vdot(Y, Y)) for Y in rays); verts = [Y for Y in rays if abs(qf(vdot(Y, Y)) - vmax) < 1e-9]
    e2 = min((vdot(vsub(Y1, Y2), vsub(Y1, Y2)) for Y1, Y2 in itertools.combinations(verts, 2)), key=qf)
    s5 = sp.sqrt(5); E2 = sp.Integer(e2[0]) + e2[1] * s5
    def area_coef(w):
        return sp.nsimplify(sp.radsimp(sp.sqrtdenest(sum(sp.Integer(w[i]) * sp.sqrt(sp.Integer(keys[i][0]) + keys[i][1] * s5) for i in range(len(keys))) / (18 * E2))))
    Acoef = sp.simplify(area_coef(X)); Bcoef = sp.simplify(area_coef([6 * h for h in H]))
    n_ = sp.Symbol('n'); S = sp.simplify(Acoef * (2 * n_ ** 2 + 2 * n_ + 1) + Bcoef * (n_ + 1) ** 2)
    # float cross-check of the exact area against the unit-triangle counts at n = 7
    Sf7 = sum(cnt * math.sqrt(qf(kq)) for cnt, kq in zip(d['exposed_unit_triangles'][7], keys)) / (18 * qf(e2))
    ok_area = abs(float(S.subs(n_, 7)) - Sf7) < 1e-9 * Sf7
    # ---- (a) distances: quasi-polynomial tests out of sample; growth
    dist = d['dist']
    qp2 = qp_test(dist, 0, 41, 2); qp2b = qp_test(dist, 5, 41, 2); qp3 = qp_test(dist, 0, 41, 3)
    growth = [(n, round(dist[n] / n ** 2, 4), round(dist[n] * math.sqrt(math.log(n)) / n ** 2, 4)) for n in (10, 20, 40, 60, N - 1) if n < N]
    # control for the test: the corner sequence (a quasi-polynomial) must be found by the same test
    qp_ctrl = qp_test(d['corners'], 1, 41, 2)
    ok = ok_b and ok_c and ok_e and ok_area and ctrl_b and ctrl_c and ctrl_e and qp_ctrl['in_sample_misses'] == 0 and qp_ctrl['out_of_sample_misses'] == 0
    allok &= ok
    out[nm] = dict(body_pieces=c, rays=r, terms=N, corners_formula_all_terms=ok_b, faces_formula_all_terms=ok_c,
                   exposed_formula_all_terms=ok_e, area_exact=str(S), area_wall_coef=str(Acoef), area_face_coef=str(Bcoef),
                   area_float_check_n7=ok_area, controls_fail=dict(corners_shifted=ctrl_b, free_faces_shifted=ctrl_c, exposed_shifted=ctrl_e),
                   dist_quasipoly_deg2_from0=qp2, dist_quasipoly_deg2_from5=qp2b, dist_quasipoly_deg3=qp3, dist_growth=growth,
                   test_control_corners_found=qp_ctrl, ok=ok)
    print(nm, json.dumps(out[nm]), flush=True)
json.dump(out, open('../results/formulas.json', 'w'), indent=1)
print("FINAL ok" if allok else "FINAL FAIL")
