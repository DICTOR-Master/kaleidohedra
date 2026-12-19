# Dodecahedron: the structural count F_D(n) and the residual X(n) (20 Dec 2026; with Claude (Anthropic)).
# PURPOSE: for the dodecahedron no closed formula holds, because rays of DIFFERENT cones can lie in one half-plane through the
# axis (see README "Formula"). This program measures how far a closed formula goes: it counts, by exact arithmetic and by its own
# geometry (hgeom.py; nothing from angle_seq.py),
#   a(n)   = distinct angles (key = A x X up to a positive factor of Q(sqrt5)), compared with results/terms.txt (control);
#   F(n)   = angle classes of the axis-cone nodes and of the nodes in the planes through the axis and another corner
#            + distinct RAYS from O of all other nodes   (what a(n) would be without cross-cone coincidences);
#   X(n)   = F(n) - a(n) >= 0, and fits F(n) - 12 Psi(n) by a quadratic quasi-polynomial of period 6.
# Usage: python3 d_structure.py NMAX terms.txt [workers] -> d_structure.json; "FINAL ok" if all checks pass.
import sys, json
from multiprocessing import Pool
from fractions import Fraction as Fr
from hgeom import *
def shell(n):
    cones, V, A = solid('D'); mA = vsc(-1, A); mv = [v for v in V if v != A and v != mA]
    out = dict(n=n)
    for rd in ('R1', 'R2'):
        offs = OFFS if (rd == 'R1' or n == 0) else OFFS[1:]
        axn, gen = set(), set()
        for T in cones:
            tgt = axn if ((A in T) or (mA in T)) else gen
            for a in range(n + 1):
                for b in range(n + 1 - a):
                    c = n - a - b
                    for o in offs: tgt.add(comb(T, (2 * a + o[0], 2 * b + o[1], 2 * c + o[2])))
        gen -= axn
        KA, KM, RG, KG = set(), set(), set(), set()
        for X in axn:
            nn = vcross(A, X)
            if nn != (Z0, Z0, Z0): KA.add(qnorm_dir(nn))
        for X in gen:
            nn = vcross(A, X)
            if nn == (Z0, Z0, Z0): continue
            k = qnorm_dir(nn); KG.add(k)
            if any(vdot(nn, v) == Z0 for v in mv): KM.add(k)
            else: RG.add(qnorm_dir(X))
        out[rd] = dict(a=len(KA | KG), KA=len(KA), KMnew=len(KM - KA), RG=len(RG), F=len(KA | KM) + len(RG))
    return out
if __name__ == '__main__':
    NMAX = int(sys.argv[1]); W = int(sys.argv[3]) if len(sys.argv) > 3 else 6
    terms = {}
    for line in open(sys.argv[2]):
        if line.startswith('#') or ':' not in line: continue
        head, vals = line.split(':'); terms[tuple(head.split()[:2])] = [int(x) for x in vals.split(',')]
    res = {}
    with Pool(W) as p:
        for i, r in enumerate(p.imap_unordered(shell, list(range(NMAX, -1, -1)))):
            res[r['n']] = r; print(f"PROGRESS {(i + 1) / (NMAX + 1):.3f} shell {r['n']} {r['R1']} {r['R2']}", flush=True)
    NPHI = 2 * 200 + 10; phi = list(range(NPHI + 1))
    for q in range(2, NPHI + 1):
        if phi[q] == q:
            for k in range(q, NPHI + 1, q): phi[k] -= phi[k] // q
    psi = lambda n: sum(phi[m] for m in range(2, n + 2)) + sum(phi[m] for m in range(n + 2, 2 * n + 4) if m % 2)
    ok = True; out = dict(shells=[res[n] for n in range(NMAX + 1)])
    for rd in ('R1', 'R2'):
        t = terms[('dodecahedron', rd)]
        c1 = all(res[n][rd]['a'] == t[n] for n in range(NMAX + 1))                       # control: own exact count = terms.txt
        c2 = all(res[n][rd]['KA'] == 12 * psi(n) + 6 and res[n][rd]['KMnew'] == 12 for n in range(NMAX + 1))
        # quadratic per residue mod 6 through the first three shells n >= 1 of the class, tested on all the others
        fit = {}; c3 = True; nchk = 0
        for r in range(6):
            ns = [n for n in range(1, NMAX + 1) if n % 6 == r]; x = ns[:3]
            def q(z):
                s = Fr(0)
                for xi in x:
                    v = Fr(res[xi][rd]['RG'])
                    for xj in x:
                        if xj != xi: v *= Fr(z - xj, xi - xj)
                    s += v
                return s
            c0 = q(0); b1 = (q(1) - q(-1)) / 2; a2 = (q(1) + q(-1)) / 2 - c0
            good = all(q(n) == res[n][rd]['RG'] for n in ns); c3 &= good; nchk += len(ns) - 3
            fit[r] = [str(a2), str(b1), str(c0), good]
        X = [res[n][rd]['F'] - res[n][rd]['a'] for n in range(NMAX + 1)]
        c4 = all(v >= 0 for v in X)
        ok &= c1 and c2 and c3 and c4
        out[rd] = dict(own_count_equals_terms=c1, axis_classes_12psi_plus_6_and_12_corner_planes=c2, RG_quasipolynomial=fit,
                       RG_fit_holds=c3, RG_fit_check_points=nchk, X=X, X_nonneg=c4)
        print(rd, 'own count = terms.txt:', c1, '| axis classes = 12 Psi + 6, corner planes 12:', c2, '| RG quasi-polynomial (a2, a1, a0 per n mod 6):', fit, 'holds', c3, 'check points', nchk)
        print(rd, 'X(n) =', X)
    json.dump(out, open('d_structure.json', 'w'))
    print('FINAL ok' if ok else 'FINAL FAIL')
