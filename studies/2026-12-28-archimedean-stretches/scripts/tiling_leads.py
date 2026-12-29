"""Necessary conditions for space-filling, for the nine Dehn-zero cap solids that pass the edge-angle test (29 Dec 2026).

Purpose: item 3 of the caps step.  For each lead (caps.json rows 8-13, 50, 53, 75):
 (1) EDGE CONFIGURATIONS.  At a general point of an edge line of a tiling the tiles are wedges along the line, or a half-space
     (a face of another tile) plus wedges (tiling.py).  All multisets of the solid's dihedral angles with sum 2 pi (or pi beside a
     face) are listed.  Each solution is proved exactly: prod (cos t + i sin t)^n = 1 (or -1), decided by the minimal polynomial of
     the real and imaginary parts (sympy, algebraic numbers); each non-solution is separated from 2 pi by more than 1e-20 at 60 digits.
 (2) LENGTH BALANCE (linear programme).  In a large ball the tiles' edges of angle class a have total length N L_a (L_a = length of
     that class in one tile), and each unit of tiling edge line with configuration c uses n_(a,c) units of class a.  So a tiling
     needs weights w_c >= 0 with  sum_c w_c n_(a,c) = L_a  for every class a.  Infeasible = no tiling in any arrangement.
     Solved exactly (rational vertex enumeration over square subsystems).
 (3) PRISMS (rows 10 and 11, right prisms).  If all copies have parallel axes, every plane across the axes cuts the tiling in a
     tiling of the plane by copies of the base.  The base polygon's sides and angles are printed; the plane question is settled by
     the classification of convex tilers (heptagon: Niven 1978, no convex polygon with 7 or more sides tiles the plane; hexagon:
     Reinhardt 1918 types 1-3, complete by Bollobas 1963), checked here exactly for the hexagon.
usage: python tiling_leads.py RESULTS_DIR
"""
import sys, os, json, itertools
from fractions import Fraction as Fr
import mpmath as mp
import sympy as sp

mp.mp.dps = 60
R = sys.argv[1] if len(sys.argv) > 1 else '../results'
rows = json.load(open(os.path.join(R, 'caps.json')))
LEADS = [8, 9, 10, 11, 12, 13, 50, 53, 75]
log = open(os.path.join(R, 'tiling_leads.log'), 'w')
g = sp.sqrt(3)   # the generator printed as g in the cube rows of caps.json (field Q(sqrt3) from the cap); checked below


def say(s):
    print(s)
    log.write(s + '\n')
    log.flush()


def cos2_sym(s):
    return sp.nsimplify(sp.sympify(s.replace('g', '(' + str(g) + ')')))


def is_zero(expr):
    expr = sp.nsimplify(expr) if expr.is_number and expr.is_rational else expr
    return sp.minimal_polynomial(expr, sp.Symbol('x')) == sp.Symbol('x')


def reinhardt(sides, angs):
    """labellings satisfying Reinhardt's types 1-3 (Grunbaum-Shephard labelling: corner A between sides a = FA and b = AB, ...)."""
    hits = []
    for start in range(6):
        for dirn in (1, -1):
            idx = [(start + dirn * k) % 6 for k in range(6)]
            Aang = [angs[i] for i in idx]

            def side(i1, i2):
                return sides[i1] if (i1 + 1) % 6 == i2 else sides[i2]
            a_, b_, c_, d_, e_, f_ = [side(idx[k - 1], idx[k]) for k in range(6)]
            A_, B_, C_, D_, E_, F_ = Aang
            t1 = abs(A_ + B_ + C_ - 360) < 1e-6 and a_ == d_
            t2 = abs(A_ + B_ + D_ - 360) < 1e-6 and a_ == d_ and c_ == e_
            t3 = all(abs(x - 120) < 1e-6 for x in (A_, C_, E_)) and a_ == b_ and c_ == d_ and e_ == f_
            if t1 or t2 or t3:
                hits.append((start, dirn, t1, t2, t3))
    return hits


# controls of the labelling: regular hexagon (types 1, 2, 3); hexagon 2,1,1,2,1,1 with all angles 120 (opposite sides equal and parallel: type 1);
# the 'house' 2,1,1,1,1,1 turned so that the long side is not first gives the same verdict as unturned (labelling independent of the start)
assert any(h[4] for h in reinhardt([1] * 6, [120] * 6)) and any(h[2] for h in reinhardt([1] * 6, [120] * 6))
assert any(h[2] for h in reinhardt([2, 1, 1, 2, 1, 1], [120] * 6))
_hs, _ha = [2, 1, 1, 1, 1, 1], [90, 90, 150, 120, 120, 150]
assert len({bool(reinhardt(_hs[k:] + _hs[:k], _ha[k:] + _ha[:k])) for k in range(6)}) == 1


out = []
checks = 0
fails = 0
for ri in LEADS:
    r = rows[ri]
    D = r['dihedrals']
    th = [mp.mpf(d['theta']) for d in D]
    # exact cos, sin of each class
    cs = []
    for d, t in zip(D, th):
        c2 = cos2_sym(d['cos2'])
        c = sp.sqrt(c2) * (1 if d['sign'] > 0 else (-1 if d['sign'] < 0 else 0))
        s = sp.sqrt(1 - c2)
        assert abs(float(c) - float(mp.cos(t))) < 1e-12 and abs(float(s) - float(mp.sin(t))) < 1e-12, 'exact cos/sin do not match the stored angle'
        cs.append((c, s))
    # lengths per class (edges are e or 2e; the class lengths from the corners)
    import numpy as np
    X = np.array(r['corners_float'], float)
    e = min(r['edge_lengths_float']) if r.get('edge_lengths_float') else None
    # class lengths: from the edges listed per class is not stored; rebuild from faces
    faces = r['faces']
    nrm = []
    for f in faces:
        P = X[f]
        n_ = np.cross(P[1] - P[0], P[2] - P[0])
        nrm.append(n_ / np.linalg.norm(n_))
    edges = {}
    for fi, f in enumerate(faces):
        for j in range(len(f)):
            a, b = f[j], f[(j + 1) % len(f)]
            edges.setdefault(frozenset((a, b)), []).append(fi)
    unit = min(np.linalg.norm(X[list(k)[0]] - X[list(k)[1]]) for k in edges)
    L = [Fr(0)] * len(D)
    for k, fs in edges.items():
        a, b = list(k)
        assert len(fs) == 2
        ang = np.pi - np.arccos(np.clip(nrm[fs[0]] @ nrm[fs[1]], -1, 1))
        ci = min(range(len(D)), key=lambda i: abs(float(th[i]) - ang))
        assert abs(float(th[ci]) - ang) < 1e-7
        ln = np.linalg.norm(X[a] - X[b]) / unit
        assert abs(ln - round(ln)) < 1e-9
        L[ci] += int(round(ln))
    assert [sum(1 for k, fs in edges.items() if True)] and sum(d['edges'] for d in D) == len(edges)
    # (1) configurations
    confs = []
    n = len(D)
    maxk = [int(2 * mp.pi / t) for t in th]
    for half in (0, 1):
        target = 2 * mp.pi - half * mp.pi
        for counts in itertools.product(*[range(m + 1) for m in maxk]):
            if sum(counts) == 0:
                continue
            tot = sum(c_ * t for c_, t in zip(counts, th))
            if abs(tot - target) < mp.mpf(10) ** -40:
                # exact: prod (c + i s)^n = (-1)^half
                z = sp.Integer(1)
                for (c, s), k_ in zip(cs, counts):
                    z = sp.expand(z * (c + sp.I * s) ** k_)
                re, im = sp.expand(sp.re(z)), sp.expand(sp.im(z))
                ok = is_zero(re - (-1) ** half) and is_zero(im)
                checks += 1
                fails += not ok
                confs.append((half, counts, ok))
            else:
                assert abs(tot - target) > mp.mpf(10) ** -20, 'near-solution not separated'
    # (2) LP: w_c >= 0, sum_c w_c n_(a,c) = L_a
    A = [[c_[1][a] for c_ in confs] for a in range(n)]
    b = L
    feas = None
    m = len(confs)
    for k in range(1, min(n, m) + 1):
        for cols in itertools.combinations(range(m), k):
            M = sp.Matrix([[A[a][j] for j in cols] for a in range(n)])
            if M.rank() < k:
                continue
            sol = None
            try:
                sol = M.solve_least_squares(sp.Matrix([sp.Rational(x.numerator, x.denominator) for x in b]))
            except Exception:
                continue
            if all(v >= 0 for v in sol) and M * sol == sp.Matrix([sp.Rational(x.numerator, x.denominator) for x in b]):
                feas = {cols[j]: sol[j] for j in range(k)}
                break
        if feas:
            break
    say(f'row {ri}: {r["solid"]}, {r["caps"]} caps, {r["symmetry"]}, V/E/F {r["V"]}/{r["E"]}/{r["F"]}' + ('' if r['equal_edged'] else ' (2e edges)'))
    for i, d in enumerate(D):
        say(f'   angle class {i}: {d["deg"]:.4f} deg, cos^2 {d["cos2"]}, {d["edges"]} edges, total length {L[i]} e')
    for half, counts, ok in confs:
        say(f'   configuration {"face + " if half else ""}' + ' + '.join(f'{k_} x {float(D[i]["deg"]):.2f}' for i, k_ in enumerate(counts) if k_) + f'  exact {ok}')
    if feas:
        say('   length balance: FEASIBLE, e.g. ' + ', '.join(f'{v} x [' + ('face + ' if confs[j][0] else '') + ' + '.join(f'{k_}x{float(D[i]["deg"]):.2f}' for i, k_ in enumerate(confs[j][1]) if k_) + ']' for j, v in feas.items()))
    else:
        say('   length balance: INFEASIBLE -> fills space in no arrangement')
    row = dict(row=ri, solid=r['solid'], caps=r['caps'], symmetry=r['symmetry'], VEF=[r['V'], r['E'], r['F']],
               classes=[dict(deg=d['deg'], cos2=d['cos2'], edges=d['edges'], length=str(L[i])) for i, d in enumerate(D)],
               configurations=[dict(face=bool(h), counts=list(c_), exact=o) for h, c_, o in confs],
               length_balance_feasible=bool(feas), witness={str(j): str(v) for j, v in (feas or {}).items()})
    # (3) prisms: base polygon
    if ri in (10, 11):
        for f, k in zip(faces, r['face_kinds']):
            if len(f) >= 6:
                P = X[f]
                nn = len(f)
                sides = [round(float(np.linalg.norm(P[(j + 1) % nn] - P[j]) / unit)) for j in range(nn)]
                angs = []
                for j in range(nn):
                    u, w = P[j - 1] - P[j], P[(j + 1) % nn] - P[j]
                    angs.append(round(float(np.degrees(np.arccos(u @ w / np.linalg.norm(u) / np.linalg.norm(w)))), 6))
                break
        row['base'] = dict(sides=sides, angles=angs)
        say(f'   right prism; base {len(sides)}-gon, sides (in e) {sides}, angles {angs} (the angle at corner j lies between sides j-1 and j)')
        if len(sides) == 7:
            say('   base: a convex heptagon; no convex polygon with 7 or more sides tiles the plane (Niven 1978) -> no tiling with all axes parallel')
            row['parallel_axes'] = 'excluded (Niven)'
        else:
            hits = reinhardt(sides, angs)
            say(f'   Reinhardt types 1-3 satisfied by some labelling: {hits if hits else "none"}')
            row['parallel_axes'] = 'excluded (Reinhardt, Bollobas)' if not hits else 'base tiles the plane: prism tiles space'
    out.append(row)
say(f'exact checks of configurations: {checks - fails}/{checks}')
json.dump(out, open(os.path.join(R, 'tiling_leads.json'), 'w'), indent=1)
say('FINAL ok' if fails == 0 else 'FINAL FAIL')
