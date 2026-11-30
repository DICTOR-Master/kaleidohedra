# Shells for the Archimedean and Catalan heptahedra bodies (30 Nov 2026, DICTO "grow the shells on compute alongside the rest of the
# group"; with Claude (Anthropic)). Same rule as shells_deep.py (every cut corner X of a piece spawns a copy moved by (2/3)(X - centre
# corner)); per shell: count vs (d+1)(d+2)/2 x body, overlaps (new shell vs itself and the two previous; LP on near pairs).
# Usage: shells_any.py DEPTH name ...   (names as in catalan7.py / archimedean11.py)
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
A = open('archimedean11.py').read(); exec(A[:A.index('allok = True; summary')])
def cat_tets(name):
    V = np.array(sorted(ARCH[[k for k in ARCH if k.startswith(name + ' (')][0]]))
    Cat = HalfspaceIntersection(np.c_[V, -np.ones(len(V))], np.zeros(3)).intersections
    Cat = np.array([p for i, p in enumerate(Cat) if all(np.linalg.norm(p - q) > 1e-9 for q in Cat[:i])])
    hc = ConvexHull(Cat); fac = {}
    for s, e in zip(hc.simplices, hc.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    return [[np.zeros(3)] + [Cat[i] for i in sorted(t)] for t in fac.values()]
def arch_tets(name):
    V = np.array(sorted(ARCH11[name])); h = ConvexHull(V); fac = {}
    for s, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    L = min(np.linalg.norm(V[a] - V[b]) for a, b in itertools.combinations(range(len(V)), 2)); out = []
    for e, vs in fac.items():
        vs = list(vs); Cf = V[vs].mean(0)
        out += [[np.zeros(3), Cf, V[a], V[b]] for a, b in itertools.combinations(vs, 2) if abs(np.linalg.norm(V[a] - V[b]) - L) < 1e-9]
    return out
def spawn(pieces): return [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in pieces for m in (1, 2, 3)]
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
D = int(sys.argv[1]); allok = True
for name in sys.argv[2:]:
    tets = cat_tets(name) if name in [k.split(' (')[0] for k in ARCH] else arch_tets(name)
    L0 = [(np.array(T, float), np.zeros(3)) for T in tets]; layers = [L0]; have = {key(*p) for p in L0}
    geo = lambda p: cut(list(p[0])) + p[1]
    for d in range(1, D + 1):
        nx = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]; have |= {key(*p) for p in nx}; layers.append(nx)
        new = [geo(p) for p in nx]; prev = [geo(p) for Lr in layers[-3:-1] for p in Lr]
        rad = max(np.linalg.norm(q - q.mean(0), axis=1).max() for q in new) * 2.2
        o = 0.0
        for a in new:
            for b in prev + new:
                if b is a or np.linalg.norm(a.mean(0) - b.mean(0)) > rad: continue
                o = max(o, common(a, b)[0])
        exp = (d + 1) * (d + 2) // 2 * len(L0); good = len(nx) == exp and o < 1e-7; allok &= good
        print(f"{name} shell {d}: {len(nx)} pieces (expected {exp}); largest overlap {o:.1e}", flush=True)
print("FINAL ok (counts as expected, no overlaps)" if allok else "FINAL FAIL")
