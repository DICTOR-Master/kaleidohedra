"""Two-parameter Goldberg families 7-IV (Lean t4Pts(b1, b2)) and 7-V (Lean t5Pts(c1, c2), taken in the rational affine image
c2 = sqrt3 c, y -> y/sqrt3, allowed since the squeeze covers every affine image; there the untilted solid is q = 0, r = sqrt3):
exact single-member test (incl_exact.classifyS, true conditions at 60 digits for every admissible real tilt) at every strictly
convex member of a rational grid, all target types 2-15 and all labellings. A pilot for the whole-family analysis: shows whether
tilts occur on open regions of members or only on curves/points. Usage: incl_grid.py FAM STEP_DEN [workers]"""
import sys, itertools, time, multiprocessing as mpc
import sympy as sp
import incl_exact as X
q, r, I = X.q, X.r, sp.I
R_ = sp.Rational
def fam4(b1, b2): return [x + I*y for x, y in [(0, 0), (b1, b2), (1, 0), (b2 + 1, 1 - b1), (-b2, b1)]]
def fam5(c1, c):  return [x + I*y for x, y in [(0, 0), (R_(1, 2), -R_(1, 2)), (c1, c), (3*c1/2 - 3*c/2 - 1, c1/2 + 3*c/2), (1, 0)]]
FAM, BOX, RID = {4: (fam4, ((0, 1), (-1, 0)), 1), 5: (fam5, ((0, 12), (-12, 0)), sp.sqrt(3))}, None, None
def convex_ccw(P):
    cr = [sp.im(sp.conjugate(P[(i+1) % 5] - P[i]) * (P[(i+2) % 5] - P[(i+1) % 5])) for i in range(5)]
    if all(c > 0 for c in cr): return P
    if all(c < 0 for c in cr): return P[::-1]
    return None
def member(args):
    fno, a, b = args
    f, _, rid = FAM[fno]
    P = convex_ccw(f(a, b))
    if P is None: return None
    hits = []
    for wt in range(2, 16):
        for lb, Q in X.labellings(P):
            SQ = X.squeezeS(Q)
            try: k, G = X.classifyS(X.polys(wt, SQ))
            except Exception as e: hits.append((wt, lb, 'ERROR ' + repr(e)[:60])); continue
            if k == 'curve': hits.append((wt, lb, 'curve'))
            elif k == 'CANDIDATE':
                for qv, rv in G:
                    if sp.simplify(qv) == 0 and sp.simplify(rv - rid) == 0: hits.append((wt, lb, 'untilted')); continue
                    res = X.true_check(wt, [sp.expand(z.subs({q: qv, r: rv})) for z in SQ])
                    if res < 1e-40: hits.append((wt, lb, f'TILT q={sp.N(qv, 8)} r={sp.N(rv, 8)}'))
            elif k == 'identity only' and rid == 1: hits.append((wt, lb, 'untilted'))
    return (a, b, X.parallel_sides(P), hits)
if __name__ == '__main__':
    fno, den = int(sys.argv[1]), int(sys.argv[2]); W = int(sys.argv[3]) if len(sys.argv) > 3 else 8
    (a0, a1), (b0, b1) = FAM[fno][1]
    pts = [(fno, R_(i, den), R_(j, den)) for i in range(a0 * den + 1, a1 * den) for j in range(b0 * den + 1, b1 * den)]
    t0 = time.time(); n = 0
    with mpc.Pool(W) as pool:
        for out in pool.imap_unordered(member, pts):
            if out is None: continue
            n += 1; a, b, par, hits = out
            real = [h for h in hits if h[2] != 'untilted']
            print(f'7-{["", "", "", "", "IV", "V"][fno]} ({a}, {b}) parallel={par}: ' + ('none' if not real else str(real)) + (f'  [untilted types {sorted({h[0] for h in hits if h[2] == "untilted"})}]' if any(h[2] == 'untilted' for h in hits) else ''), flush=True)
    print(f'convex members tested: {n} ({time.time()-t0:.0f} s)', flush=True)

print('run complete; results above are the outcome, read and recorded by hand', flush=True); print('FINAL ok', flush=True)
