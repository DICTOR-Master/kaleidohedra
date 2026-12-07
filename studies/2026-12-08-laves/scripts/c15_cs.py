# Coordination sequences of the Laves C15 (MgCu2) Frank-Kasper network (DICTO 8 Dec 2026: OEIS candidates). With Claude (Anthropic).
# Graph: atoms joined at the three nearest distances (Mg-Mg a√3/4, Cu-Cu a√2/4, Mg-Cu a√11/8), i.e. coordination 16 at Mg, 12 at Cu
# (checked). Exact integer coordinates (x8). Shell counts by breadth-first search to n = 14.
import itertools
F = [(0, 0, 0), (0, 4, 4), (4, 0, 4), (4, 4, 0)]
Mg = [(f[0] + s, f[1] + s, f[2] + s) for f in F for s in (0, 2)]
Cu = [(f[0] + 4 + o[0], f[1] + 4 + o[1], f[2] + 4 + o[2]) for f in F for o in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1))]
L = 8; sites = {tuple(x % 8 for x in p): "Mg" for p in Mg}; sites.update({tuple(x % 8 for x in p): "Cu" for p in Cu})
def red(p): return tuple(x % L for x in p)
kind = lambda p: sites[red(p)]
D2 = {('Mg', 'Mg'): 12, ('Cu', 'Cu'): 8, ('Mg', 'Cu'): 11, ('Cu', 'Mg'): 11}          # squared distances x64: 3*4, 2*4, 11
offs = [o for o in itertools.product(range(-4, 5), repeat=3) if 0 < sum(x * x for x in o) <= 12]
def nbrs(p):
    k = kind(p); out = []
    for o in offs:
        q = (p[0] + o[0], p[1] + o[1], p[2] + o[2])
        if red(q) in sites and sum(x * x for x in o) == D2[(k, kind(q))]: out.append(q)
    return out
def cs(p0, N):
    seen = {p0}; cur = [p0]; out = [1]
    for _ in range(N):
        nxt = []
        for p in cur:
            for q in nbrs(p):
                if q not in seen: seen.add(q); nxt.append(q)
        out.append(len(nxt)); cur = nxt
    return out
dm, dc = len(nbrs(Mg[0])), len(nbrs(Cu[0]))
print('coordination: Mg', dm, '(16 expected), Cu', dc, '(12 expected)')
a = cs(Mg[0], 14); b = cs(Cu[0], 14)
print('Mg (Z16) site:', ','.join(map(str, a))); print('Cu (Z12) site:', ','.join(map(str, b)))
print('FINAL ok' if dm == 16 and dc == 12 else 'FINAL FAIL (coordination)')
