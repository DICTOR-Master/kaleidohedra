"""Main-term constants K(map, l, l') with  sum_{n<=N} Z_{l l'}(n) = K N^2 + o(N^2)  (README section 2).

K = pi_diag * sum_{e,e'>=1} sum_g (lam/e)^2 * |(p x q).w| / (2|w|^2) * G/36^2 * #{r in R_g : w~.r = g d/G (mod 36)} * [G | g d]
with w = g lam' e (1,1,1) - lam e' m,  G = gcd(w),  w~ = w/G,  d = lam' mu - lam mu',  p, q the ends of the chord
m.x = g lam' e/(lam e') of the window triangle on sigma = 1, R_g the admissible classes of t mod 36
(primitive at 2 and 3, content's {2,3}-part g, parity flags), pi_diag = 9/pi^2 if l = l' else 1,
and for lam = 2 only odd e.
On the diagonal l = l' the sum is taken over coprime (e, e') and multiplied by 3/2 (lam = 1) or 9/8 (lam = 2).
"""
import sys, os, json, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from golden import MD, MAPS, FORMS, ODD_FORM, admissible_r, apply, one_odd
from math import gcd

GS = (1, 2, 3, 6, 9, 18)

def tables(name, g, ft, ftp):
    """cnt4[w mod 4 (3 axes), beta mod 4], cnt9[...]; checks R_g = R4 x R9."""
    md = MD[name]
    g2, g3 = gcd(g, 4), gcd(g, 9)
    R = [(a, b, c) for a in range(36) for b in range(36) for c in range(36) if admissible_r(md, (a, b, c), g, ft, ftp)]
    R4 = sorted({(a % 4, b % 4, c % 4) for a, b, c in R}); R9 = sorted({(a % 9, b % 9, c % 9) for a, b, c in R})
    assert len(R) == len(R4) * len(R9), (name, g, ft, ftp)
    c4 = np.zeros((4, 4, 4, 4), dtype=np.int64); c9 = np.zeros((9, 9, 9, 9), dtype=np.int64)
    for w0 in range(4):
        for w1 in range(4):
            for w2 in range(4):
                for r in R4: c4[w0, w1, w2, (w0*r[0] + w1*r[1] + w2*r[2]) % 4] += 1
    for w0 in range(9):
        for w1 in range(9):
            for w2 in range(9):
                for r in R9: c9[w0, w1, w2, (w0*r[0] + w1*r[1] + w2*r[2]) % 9] += 1
    return c4, c9, len(R)

def chord_val(m, kappa, w):
    """|(p x q).w| / (2 |w|^2) for the chord m.x = kappa of the triangle P1=(1,0,0), P2=(0,1,0), P3=(0,1/2,1/2)."""
    P = np.array([[1., 0., 0.], [0., 1., 0.], [0., .5, .5]])
    v = P @ np.array(m, dtype=float)          # values at P1, P2, P3
    def pt(i, j):                              # point on edge PiPj where m.x = kappa
        lam_ = (kappa - v[i]) / (v[j] - v[i])
        return P[i][None, :] * (1 - lam_)[:, None] + P[j][None, :] * lam_[:, None]
    # edges crossed: (P1,P2) always when v1 < kappa < v2; second edge P1P3 if kappa < v3 else P3P2
    p = pt(0, 1)
    q = np.where((kappa < v[2])[:, None], pt(0, 2), pt(2, 1))
    cr = np.cross(p, q)
    wf = w.astype(float)
    return np.abs((cr * wf).sum(1)) / (2 * (wf * wf).sum(1))

def K_partial(name, i, j, Es):
    md = MD[name]; m = np.array(md.m, dtype=np.int64)
    lam, mu = FORMS[i]; lamp, mup = FORMS[j]; d = lamp * mu - lam * mup
    tabs = {g: tables(name, g, ODD_FORM[i], ODD_FORM[j]) for g in GS}
    out, acc, Es = [], 0.0, sorted(Es)
    comp = 0.0
    for e in range(1, Es[-1] + 1):
        se = 0.0
        if not (lam == 2 and e % 2 == 0):
            for g in GS:
                c4, c9, nR = tabs[g]
                if nR == 0: continue
                # kappa = g lamp e/(lam e') in (mmin, mmax)
                lo = (g * lamp * e) // (lam * md.mmax) + 1
                hi = -((-g * lamp * e) // (lam * md.mmin)) - 1
                if hi < lo: continue
                ep = np.arange(lo, hi + 1, dtype=np.int64)
                if i == j:                      # diagonal: coprime (e, e') only, times sum over h (below)
                    ep = ep[np.gcd(ep, e) == 1]
                    if ep.size == 0: continue
                w = g * lamp * e - lam * ep[:, None] * m[None, :]
                G = np.gcd(np.gcd(w[:, 0], w[:, 1]), w[:, 2])
                ok = (g * d) % G == 0
                if not ok.any(): continue
                ep, w, G = ep[ok], w[ok], G[ok]
                wt = w // G[:, None]; beta = (g * d) // G
                cnt = c4[wt[:, 0] % 4, wt[:, 1] % 4, wt[:, 2] % 4, beta % 4] * c9[wt[:, 0] % 9, wt[:, 1] % 9, wt[:, 2] % 9, beta % 9]
                if not cnt.any(): continue
                kappa = g * lamp * e / (lam * ep.astype(float))
                val = chord_val(md.m, kappa, w)
                se += float((val * G * cnt).sum()) * (lam / e) ** 2 / 1296.0
        # Kahan
        y = se - comp; t = acc + y; comp = (t - acc) - y; acc = t
        if e in Es: out.append(acc)
    # diagonal: term(he, he') = term(e, e')/h^2, so sum over all = sum over coprime times sum_h h^-2 (h odd if lam = 2);
    # with the primitive density 9/pi^2 at p >= 5 this gives the rational factor 3/2 (lam = 1) or 9/8 (lam = 2)
    fac = (1.5 if lam == 1 else 1.125) if i == j else 1.0
    return [x * fac for x in out]

if __name__ == '__main__':
    Es = [int(x) for x in sys.argv[1].split(',')]
    from multiprocessing import Pool
    jobs = [(nm, i, j, Es) for nm in MAPS for i in range(5) for j in range(5)]
    with Pool(24) as pool:
        res = pool.starmap(K_partial, jobs)
    out = {f'{nm}|{i}|{j}': r for (nm, i, j, _), r in zip(jobs, res)}
    json.dump({'E': Es, 'K': out}, open(sys.argv[2], 'w'), indent=1)
    tot = [sum(r[k] for r in res) for k in range(len(Es))]
    print('E', Es); print('sum K', tot)
