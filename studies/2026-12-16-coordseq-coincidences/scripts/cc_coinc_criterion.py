"""Cell-contact coincidences: the three sums (Fable for DICTO, 16 Dec 2026). Purpose: test how far the proved form of the count
explains the coincidences. From the walk sets and the 3 sigma law, the number of atoms within n steps is
   B(n) = sum over the layers t with d(t) <= n of F(2n - kappa(t), w(t)),   F(s, w) = T_{s+1} + (s^2 - w^2)/4
        = (3n^2 + 3n + 1) N(n) - 3n K(n) + Q(n)/4,
N(n) = number of layers reached, K(n) = sum of kappa, Q(n) = sum of 3 kappa (kappa - 2) - w^2 over the layers reached.
So two atoms with the same three sums for the layers arriving at each step d (n_d, k_d, q_d) have the same counts (proved).
Here: for every atom kind of every primitive word up to period P, to n = N: the count sequence (from d, kappa, w found by two
shortest-path searches; control: B(n) by the two forms agree), the three sums, and the full per-layer list (d, kappa, |w|);
then the partitions by (1) sequence, (2) the three sums, (3) the per-layer list, (4) environment up to mirror are compared.
With Claude (Anthropic). Usage: cc_coinc_criterion.py P N"""
import sys, os, itertools, heapq
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import cc_network as N_
P_, NN = int(sys.argv[1]), int(sys.argv[2])
def words(P):
    out = []
    for n in range(1, P + 1):
        for w in itertools.product('ch', repeat=n):
            w = ''.join(w)
            if n > 1 and any(n % d == 0 and w == w[:d] * (n // d) for d in range(1, n)): continue
            if min(w[k:] + w[:k] for k in range(n)) != w: continue
            out.append(w)
    return out
def envkey(word, k, up):
    p = len(word)
    a = ''.join(word[(k + i) % p] for i in range(p)) if up else ''.join(word[(k - i) % p] for i in range(p))
    return a
def run(word):
    res = []; p = len(word)
    for k0 in range(p):
        lo, hi = k0 - 2 * NN - 4, k0 + 2 * NN + 4
        e = N_.signs_of_word(word, lo - 3, hi + 3); ef = lambda k: e[k]
        w = {}
        for k in range(lo - 2, hi + 3): w[2 * k] = w[2 * k + 1] = sum((1 if e[i] else -1) for i in range(lo - 2, k))
        B = {t: N_.bonds(ef, t) for t in range(2 * lo, 2 * hi + 2)}
        for up in (False, True):
            t0 = 2 * k0 + up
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
            lay = [(d[t], kap[t], abs(w[t] - w[t0])) for t in d if d[t] <= NN]
            sums = defaultdict(lambda: [0, 0, 0])
            for dd, kk, ww in lay: s = sums[dd]; s[0] += 1; s[1] += kk; s[2] += 3 * kk * (kk - 2) - ww * ww
            seq = []; ok = True; prev = 0
            for n in range(NN + 1):
                b1 = sum((2 * n - kk + 1) * (2 * n - kk + 2) // 2 + ((2 * n - kk) ** 2 - ww * ww) // 4 for dd, kk, ww in lay if dd <= n)
                Nn = sum(sums[x][0] for x in range(n + 1)); Kn = sum(sums[x][1] for x in range(n + 1)); Qn = sum(sums[x][2] for x in range(n + 1))
                ok &= 4 * b1 == 4 * (3 * n * n + 3 * n + 1) * Nn - 12 * n * Kn + Qn
                seq.append(b1 - prev); prev = b1
            res.append((word, k0, up, tuple(seq), tuple(tuple(sums[x]) for x in range(NN + 1)), tuple(sorted(lay)), ok))
    return res
if __name__ == '__main__':
    import multiprocessing as mp
    WS = words(P_)
    with mp.get_context('fork').Pool(min(24, os.cpu_count() or 1)) as pool: R = [x for r in pool.map(run, WS, chunksize=4) for x in r]
    print(f'{len(WS)} words, {len(R)} atom kinds, period <= {P_}, n <= {NN}; the two forms of B(n) agree for all: {all(x[6] for x in R)}')
    ctrl = [x for x in R if x[0] == 'c']; print('control c:', list(ctrl[0][3][:6]), '(exact BFS: 1, 16, 66, 156, 286)')
    def part(key):
        g = defaultdict(set)
        for x in R: g[key(x)].add(envkey(x[0], x[1], x[2]))
        return g
    def canon(env): return min(env, env[0] + env[:0:-1])       # mirror of an environment read from an upper atom: own letter, then reversed
    gs, g3, gl = part(lambda x: x[3]), part(lambda x: x[4]), part(lambda x: x[5])
    envs = set(e for v in gs.values() for e in v)
    print(f'environments {len(envs)}; classes by sequence {len(gs)}; by the three sums {len(g3)}; by the per-layer list (d, kappa, |w|) {len(gl)}')
    def pairs(g): return {frozenset((a, b)) for v in g.values() for a in v for b in v if a < b}
    ps, p3, pl = pairs(gs), pairs(g3), pairs(gl)
    print(f'equal pairs: sequence {len(ps)}; three sums {len(p3)}; per-layer list {len(pl)}')
    print(f'three sums equal but sequence not: {len(p3 - ps)} (must be 0: proved); sequence equal but three sums not: {len(ps - p3)}')
    print(f'sequence equal and per-layer list not: {len(ps - pl)} (the coincidences that are not a relabelling of layers)')
    for pr in sorted(tuple(sorted(x)) for x in (ps - p3))[:10]: print('   sequence only:', pr)
    print('FINAL ok' if all(x[6] for x in R) and not (p3 - ps) and list(ctrl[0][3][:5]) == [1, 16, 66, 156, 286] else 'FINAL FAIL')
