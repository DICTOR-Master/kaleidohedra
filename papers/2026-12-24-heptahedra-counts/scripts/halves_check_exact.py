# Usage: run in a copy of studies/2026-12-24-heptahedra-shell-distances/scripts (needs its shell_counts.py, angle_seq_20dec.py, layer2.py).
# Referee check (31 Dec 2026): the inclusions of Section 3 between the directions of the outward half (moved pieces of shell n)
# and the inward half (turned pieces of whole shell n). Code of the shell-distances study (shell_counts.py), exact keys.
import sys, numpy as np
src = open('shell_counts.py').read().split("t0 = time.time(); old")[0]
sys.argv = ['x', '0', '0', '0', '0', '0']; exec(src)
def keys(Wr, w, m):
    def dot(Wr, V):
        a = Wr[:, 0::2]; b = Wr[:, 1::2]; va = np.array([c[0] for c in V], np.int64); vb = np.array([c[1] for c in V], np.int64)
        return (a * va + 5 * b * vb).sum(1), (a * vb + b * va).sum(1)
    ua, ub = dot(Wr, w); va, vb = dot(Wr, m)
    keep = ~((ua == 0) & (ub == 0) & (va == 0) & (vb == 0)); ua, ub, va, vb = ua[keep], ub[keep], va[keep], vb[keep]
    z = (ua == 0) & (ub == 0)
    p = va * ua - 5 * vb * ub; q = vb * ua - va * ub; N = ua * ua - 5 * ub * ub
    sgn = np.where(N < 0, -1, 1); p, q, N = p * sgn, q * sgn, N * sgn
    g = np.gcd(np.gcd(p, q), N); g[g == 0] = 1
    K = np.stack([qsign_np(ua, ub), p // g, q // g, N // g], 1)
    K[z] = np.stack([np.zeros(z.sum(), np.int64), qsign_np(va[z], vb[z]), np.zeros(z.sum(), np.int64), np.zeros(z.sum(), np.int64)], 1)
    return {tuple(r) for r in K}
NMAX = 40
for nm in ('cube', 'icosahedron'):
    body, A, w, mv = setup(nm); TM = [tmat(T) for T in body]
    def half(n, kind):
        out = []
        for Tm in TM:
            base = comps_np(n if kind == 'H' else n - 1)
            if len(base) == 0: continue
            lat = (2 * base)[:, None, :] + (OFF if kind == 'H' else (2 - OFF))[None, :, :]
            out.append(lat.reshape(-1, 3) @ Tm)
        return keys(np.vstack(out), w, mv) if out else set()
    prev = half(0, 'H'); res = []
    for n in range(1, NMAX + 1):
        out_n = half(n, 'H'); in_n = half(n, 'W')
        res.append((n, prev <= in_n, in_n <= out_n))
        prev = out_n
    if nm == 'cube': print(nm, 'inward_n contains outward_{n-1} and lies in outward_n for all n=1..%d:' % NMAX, all(a and b for _, a, b in res))
    else: print(nm, 'n where an inclusion holds:', [(n, a, b) for n, a, b in res if a or b])
