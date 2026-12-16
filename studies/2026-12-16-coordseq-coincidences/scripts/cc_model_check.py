"""The walk sets of the cell-contact network against the exact BFS data (Fable for DICTO, 16 Dec 2026). Purpose: check every statement
of the Lean module CellContact.lean on the ground truth (cellcontact_counts.py: BFS on the exact cells). For each atom kind of the
data file, with the network of cc_network.py and explicit point sets in Z^2 (no formula used):
 (1) ball(n, t) = the points of layer t within n steps, built step by step from the step sets;
     the count of shell n = sum over t of |ball(n, t)| - |ball(n-1, t)| must equal the BFS count;
 (2) ball(n, t) = S(P, M) as point sets, with P + M = sigma_n(t) = the largest size of a walk of n steps to layer t (in-layer step
     2, slanted bond and c-step 1, vertical bond and h-step 0) and P - M = w(t) - w(t0) (signed slanted crossings);
 (3) |S(P, M)| = T_{s+1} + (s^2 - w^2)/4, s = P + M, w = P - M;
 (4) sigma_n(t) = 2n - kappa(t) for every n >= d(t): d(t) = fewest steps to layer t, kappa(t) = least cost of a walk to layer t
     (cost: in-layer 0, slanted bond and c-step 1, vertical bond and h-step 2), d and kappa found separately (two shortest-path
     searches), so (4) includes: a walk of fewest steps has the least cost.
With Claude (Anthropic). Usage: cc_model_check.py datafile K [NMAX]   (NMAX: check to this shell only, default K)"""
import sys, os, re, heapq
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import cc_network as N
SC = {}
def Sc(a, b):
    if (a, b) not in SC: SC[(a, b)] = N.S(a, b)
    return SC[(a, b)]
def check(job):
    word, k0, upper, seq, NM = job; p = len(word)
    lo, hi = k0 - 2 * NM - 4, k0 + 2 * NM + 4
    e = N.signs_of_word(word, lo - 3, hi + 3); ef = lambda k: e[k]
    t0 = 2 * k0 + (1 if upper else 0)
    w = {}
    for k in range(lo - 2, hi + 3): w[2 * k] = w[2 * k + 1] = sum((1 if e[i] else -1) for i in range(lo - 2, k))
    B = {t: N.bonds(ef, t) for t in range(2 * lo, 2 * hi + 2)}
    # shortest searches: fewest steps d, least cost kappa
    def dijk(costf):
        best = {t0: 0}; pq = [(0, t0)]
        while pq:
            c, t = heapq.heappop(pq)
            if best[t] != c or t not in B: continue
            for t2, a, b, _ in B[t]:
                c2 = c + costf(a + b)
                if c2 < best.get(t2, 10 ** 9): best[t2] = c2; heapq.heappush(pq, (c2, t2))
        return best
    d = dijk(lambda s: 1); kap = dijk(lambda s: 2 - s)
    ball = {t0: frozenset({(0, 0)})}; sig = {t0: 0}; err = []
    counts = [1]
    for n in range(1, NM + 1):
        nb = {}; ns = {}
        for t, X in ball.items():
            for t2, a, b, sz in [(t, 1, 1, 2)] + [(t2, a, b, a + b) for t2, a, b, _ in B[t]]:
                Y = N.msum(X, Sc(a, b))
                nb[t2] = nb[t2] | Y if t2 in nb else Y
                if ns.get(t2, -1) < sig[t] + sz: ns[t2] = sig[t] + sz
        counts.append(sum(len(X) for X in nb.values()) - sum(len(X) for X in ball.values()))
        ball, sig = nb, ns
        for t, X in ball.items():
            s = sig[t]; dw = w[t] - w[t0]
            if (s + dw) % 2 or s < abs(dw): err.append(('parity', n, t)); continue
            P, M = (s + dw) // 2, (s - dw) // 2
            if n <= 8 or n == NM:
                if X != Sc(P, M): err.append(('set', n, t))
            if 4 * len(X) != 2 * (s + 1) * (s + 2) + s * s - dw * dw: err.append(('count', n, t))
            if not (d[t] <= n and s == 2 * n - kap[t]): err.append(('sigma', n, t, s, kap[t], d[t]))
        for t in d:
            if d[t] <= n and t not in ball: err.append(('reach', n, t))
    if counts != list(seq[:NM + 1]): err.append(('bfs', counts, seq[:NM + 1]))
    return word, k0, upper, err
if __name__ == '__main__':
    import multiprocessing as mp
    fn, K = sys.argv[1], int(sys.argv[2]); NM = int(sys.argv[3]) if len(sys.argv) > 3 else K
    jobs = []
    for line in open(fn):
        m = re.match(r'(\w+) layer (\d+) (lower|upper): cells \[([\d, ]+)\]', line)
        if not m: continue
        word, j, side, seq = m.group(1), int(m.group(2)), m.group(3), [int(x) for x in m.group(4).split(',')]
        p = len(word); jobs.append((word, (j + p + 3 * K + 6) % p, side == 'upper', seq, NM))
    with mp.get_context('fork').Pool(min(24, os.cpu_count() or 1)) as pool: R = pool.map(check, jobs, chunksize=4)
    bad = [r for r in R if r[3]]
    for r in bad[:8]: print('MISMATCH', r[0], r[1], r[2], r[3][:3])
    print(f'{os.path.basename(fn)}: {len(R)} atom kinds, shells 0..{NM}: BFS counts, ball = S(P, M) as sets (n <= 8 and n = {NM}), count formula, sigma = 2n - kappa: {len(bad)} kinds with a mismatch')
    print('FINAL ok' if R and not bad else 'FINAL FAIL')
