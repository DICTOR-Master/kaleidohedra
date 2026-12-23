# Rays of a middle cone with the angle of an axis class (counterparts of the dodecahedron's families L and S) on a Penta-die family
# member: where they are, and the first whole shell at which each family gives a merge. 23 Dec 2026, DICTO's avenue 3; with Claude (Anthropic).
# PURPOSE: structure.py found, for each pair (middle cone j, axis cone k), the rational quadratic form Q_jk(t) whose zeros are the rays of j
# with a rational ratio U : V in the basis of k's two non-axis corners. A ray t >= 0 of cone j has the angle of the axis class (p : q) of k
# iff Q_jk(t) = 0, U(t) > 0, V(t) > 0 and U : V = p : q. The merge is counted at shell n iff t is present (rule of round 1, step 1:
# level s | n or n+1; or all entries > 0 and s | n+2; or exactly one odd entry with a positive even entry and s | 2n+1 or 2n+3) and the
# class (p : q) is present in the axis cone (p + q <= n+1, or p + q odd and <= 2n+3). Exact integers and Q(sqrt5) throughout.
# Usage: axisfam.py TAG LMAX [all]  (rays up to level LMAX on every plane and conic that crosses the region; 'all': every pair, as a check of the screen)
import sys, os, itertools, math
HERE = os.path.dirname(os.path.abspath(__file__))
TAG = sys.argv[1]; LMAX = int(sys.argv[2]); ALL = len(sys.argv) > 3 and sys.argv[3] == 'all'
sys.argv = [sys.argv[0], TAG, '0']
exec(open(os.path.join(HERE, 'shells.py')).read().split('# ---------- whole-shell triples')[0])
F = Fr
from collections import Counter
def zvec(X): return (vdot(X, w), vdot(X, mv))
def present_ray(t, n):
    s = sum(t)
    if n % s == 0 or (n + 1) % s == 0: return True
    if all(t) and (n + 2) % s == 0: return True
    odd = [x % 2 for x in t]
    if sum(odd) == 1 and any(x > 0 and x % 2 == 0 for x in t) and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0): return True
    return False
def present_axis(m, n): return m <= n + 1 or (m % 2 == 1 and m <= 2 * n + 3)
def first_shell(t, m, NMAXS=20000):
    lo = max(1, m - 1 if m % 2 == 0 else (m - 3) // 2)
    s = sum(t)
    for n in range(lo, NMAXS):
        if present_ray(t, n) and present_axis(m, n): return n
    return None
ST = json.load(open(os.path.join(HERE, f'../results/structure_{TAG}.json')))
def run(cones, pts, a_id, ma_id, flagged):
    allc = [(ids, a_id in ids or ma_id in ids) for ids, T in cones]
    res = Counter(); firsts = []
    for ids_k, axk in allc:
        if not axk: continue
        ck = [c for c in ids_k if c not in (a_id, ma_id)]
        (uC, vC), (uB, vB) = zvec(pts[ck[0]]), zvec(pts[ck[1]])
        Dk = qsub(qmul(uC, vB), qmul(vC, uB)); sD = qsign(Dk)
        for ids_j, axj in allc:
            if axj or (not ALL and (tuple(ids_j), tuple(ids_k)) not in flagged): continue
            zs = [zvec(pts[r]) for r in ids_j]
            N1 = [qsub(qmul(u, vB), qmul(v, uB)) for u, v in zs]; N2 = [qsub(qmul(uC, v), qmul(vC, u)) for u, v in zs]
            # Q(t) = sqrt5-part of N1(t) conj(N2(t)): integer coefficients of t_a t_b
            def Qv(t):
                n1 = (sum(c[0] * x for c, x in zip(N1, t)), sum(c[1] * x for c, x in zip(N1, t)))
                n2 = (sum(c[0] * x for c, x in zip(N2, t)), sum(c[1] * x for c, x in zip(N2, t)))
                return n1, n2, n1[1] * n2[0] - n1[0] * n2[1]
            best = None; cnt = 0
            for s in range(1, LMAX + 1):
                for a in range(s + 1):
                    for b in range(s + 1 - a):
                        t = (a, b, s - a - b)
                        if math.gcd(math.gcd(a, b), s - a - b) != 1: continue
                        if {ids_j[r] for r in range(3) if t[r]} <= set(ids_k): continue   # a ray of a wall shared with the axis cone: the same ray
                        n1, n2, q = Qv(t)
                        if q != 0: continue
                        if qsign(n1) * sD <= 0 or qsign(n2) * sD <= 0: continue
                        # U : V = n1 : n2, both in K with n1 conj(n2) rational -> ratio rational
                        r = qmul(n1, (n2[0], -n2[1])); Nn = n2[0] * n2[0] - 5 * n2[1] * n2[1]
                        ratio = F(r[0], Nn); p, qq = ratio.numerator, ratio.denominator
                        if p <= 0: continue
                        cnt += 1; fs = first_shell(t, p + qq)
                        if fs is not None and (best is None or fs < best[0]): best = (fs, t, (p, qq))
            if cnt:
                res['pairs with such rays (level <= LMAX)'] += 1
                firsts.append(dict(j=list(ids_j), k=list(ids_k), rays=cnt, first=best))
    return res, firsts
out = {}
for nm, args in (('member_' + TAG, (cones_p, PI, Aid, mAid)), ('dodecahedron', (cones_d, dpts, dA, dmA))):
    # only the pairs whose plane or conic crosses the region (structure.py, section 6); the others have no such ray
    flagged = {(tuple(d['j']), tuple(d['k'])) for d in ST[nm]['axis_class_family_list']}
    res, firsts = run(*args, flagged)
    firsts.sort(key=lambda d: d['first'][0] if d['first'] else 10 ** 9)
    out[nm] = dict(summary=dict(res), pairs=firsts)
    print(nm, dict(res), 'earliest shells:', [(d['first'][0], d['first'][1], d['first'][2]) for d in firsts[:12] if d['first']], flush=True)
json.dump(out, open(os.path.join(HERE, f'../results/axisfam_{TAG}' + ('_all' if ALL else '') + '.json'), 'w'), indent=0, default=str)
# control (must hold): the dodecahedron's families start early (L at shell 4, Theorem 11.1; the conic S1 at shell 3, level 9)
ok = bool(out['dodecahedron']['pairs']) and out['dodecahedron']['pairs'][0]['first'][0] in (3, 4)
print("FINAL ok" if ok else "FINAL FAIL")
