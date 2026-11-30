# Deeper shells (30 Nov 2026, DICTO "build out a few more shells ... see if we seem to be heading for an infinite cycle"; with
# Claude (Anthropic)). Rule of layer2.py to depth D for each solid; per shell: count (expected (n+1)(n+2)/2 x body), overlaps of the
# new shell with itself and with the previous two shells (LP, near pairs only), and the hull shape check: hull of the cluster vs
# the core body's hull scaled (same face normals).
import sys, itertools, time, numpy as np
from scipy.spatial import ConvexHull
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
def spawn(pieces):
    return [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in pieces for m in (1, 2, 3)]
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
def normals(V):
    h = ConvexHull(V); return {tuple(np.round(e[:3], 6)) for e in h.equations}
D = int(sys.argv[1]); S = solids(); allok = True; t0 = time.time()
for nm in sys.argv[2:]:
    L0 = [(np.array(T, float), np.zeros(3)) for T in S[nm]]; layers = [L0]; have = {key(*p) for p in L0}
    geo = lambda p: cut(list(p[0])) + p[1]
    n0 = normals(np.vstack([geo(p) for p in L0]))
    for d in range(1, D + 1):
        nxt = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]
        have |= {key(*p) for p in nxt}; layers.append(nxt)
        new = [geo(p) for p in nxt]; prev = [geo(p) for Lr in layers[-3:-1] for p in Lr]
        o1 = max([ov(a, b) for a in new for b in prev] or [0]); o2 = max([ov(a, b) for a, b in itertools.combinations(new, 2)] or [0])
        expect = (d + 1) * (d + 2) // 2 * len(L0)
        cl = np.vstack([geo(p) for Lr in layers for p in Lr]); same = normals(cl) == n0
        good = len(nxt) == expect and o1 < 1e-7 and o2 < 1e-7; allok &= good
        print(f"{nm} shell {d}: {len(nxt)} pieces (expected {expect}); overlap {max(o1, o2):.1e}; hull has the core's face directions: {same}  [{time.time() - t0:.0f}s]", flush=True)
print("FINAL ok (counts as expected, no overlaps)" if allok else "FINAL FAIL")
