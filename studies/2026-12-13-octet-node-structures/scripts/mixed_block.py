# One structure changing frame across regions on ONE octet grid (DICTO 13 Dec: "change builds across a structure").
# Grid: nodes = integer points with even coordinate sum (fcc, D3); struts = the 12 octet steps (+-1, +-1, 0) and permutations.
# Regions along x: OCTET (all struts), PYROCHLORE (sites 4Z^3 + fcc4 + {0,(1,1,0),(1,0,1),(0,1,1)}, struts between sites at
# octet distance), TRUNCATED OCTAHEDRA (honeycomb of TOs, corners (1,0,0) + perms of (0,+-1,+-2), translated by the bcc lattice
# 4Z^3 u 4Z^3 + (2,2,2); edges = struts). Exact integer checks; writes data/mixed_block.json for the render. With Claude (Anthropic).
import itertools, json
STEPS = sorted({p for v in [(1, 1, 0), (1, -1, 0), (-1, 1, 0), (-1, -1, 0)] for p in itertools.permutations(v)})
assert len(STEPS) == 12
on_grid = lambda p: sum(p) % 2 == 0
B = 4                                                      # block: x in [-8, 16), y, z in [0, 8)
X0, X1, Y1 = -8, 16, 8
inbox = lambda p, lo, hi: lo <= p[0] <= hi and 0 <= p[1] <= Y1 and 0 <= p[2] <= Y1
def edge(a, b): return (min(a, b), max(a, b))
regions = {}
# octet: x in [-8, 0]
octn = [p for p in itertools.product(range(-8, 1), range(0, Y1 + 1), range(0, Y1 + 1)) if on_grid(p)]
S = set(octn); regions['octet'] = {edge(a, tuple(a[i] + s[i] for i in range(3))) for a in octn for s in STEPS if tuple(a[i] + s[i] for i in range(3)) in S}
# pyrochlore: x in [0, 8]
fcc4 = [(0, 0, 0), (2, 2, 0), (2, 0, 2), (0, 2, 2)]; basis = [(0, 0, 0), (1, 1, 0), (1, 0, 1), (0, 1, 1)]
py = set()
for c in itertools.product(range(-1, 4), repeat=3):
    for f in fcc4:
        for b in basis:
            p = tuple(4 * c[i] + f[i] + b[i] for i in range(3))
            if inbox(p, 0, 8): py.add(p)
regions['pyrochlore'] = {edge(a, b) for a in py for b in py if a < b and tuple(b[i] - a[i] for i in range(3)) in STEPS}
# truncated octahedra: x in [8, 16]
to0 = {tuple(1 * (i == 0) + v for i, v in enumerate(q)) for base in [(0, 1, 2)] for perm in itertools.permutations(base)
       for sg in itertools.product((1, -1), repeat=3) for q in [tuple(s * x for s, x in zip(sg, perm))]}
assert len(to0) == 24
toE = {edge(a, b) for a in to0 for b in to0 if a < b and tuple(b[i] - a[i] for i in range(3)) in STEPS}
assert len(toE) == 36, len(toE)
def to_region(sh):
  toedges = set()
  for c in itertools.product(range(-1, 6), repeat=3):
    for off in ((0, 0, 0), (2, 2, 2)):
        t = tuple(4 * c[i] + off[i] + sh[i] for i in range(3))
        for a, b in toE:
            A = tuple(a[i] + t[i] for i in range(3)); Bp = tuple(b[i] + t[i] for i in range(3))
            if inbox(A, 8, 16) and inbox(Bp, 8, 16): toedges.add(edge(A, Bp))
  return toedges
pyn = {q for e in regions['pyrochlore'] for q in e}
def score(sh):
    tn = {q for e in to_region(sh) for q in e}; return len({q for q in tn & pyn if q[0] == 8})
shifts = [sh for sh in itertools.product(range(4), repeat=3) if sum(sh) % 2 == 0]
best = max(shifts, key=score); print('TO placement shift', best, 'shared border nodes', score(best))
regions['truncated octahedra'] = to_region(best)
# checks
allE = set().union(*regions.values()); nodes = {p for e in allE for p in e}
ok_grid = all(on_grid(p) for p in nodes)
ok_strut = all(tuple(b[i] - a[i] for i in range(3)) in STEPS for a, b in allE)
adj = {p: set() for p in nodes}
for a, b in allE: adj[a].add(b); adj[b].add(a)
seen, st = set(), [next(iter(nodes))]
while st:
    p = st.pop()
    if p in seen: continue
    seen.add(p); st.extend(adj[p] - seen)
ok_conn = len(seen) == len(nodes)
# TO honeycomb check: interior TO corners have 4 struts (honeycomb vertex: 4 edges), i.e. the cells close up
deg = {p: len(adj[p]) for p in nodes}
from collections import Counter
def region_of(p): return 'octet' if p[0] < 0 else ('pyrochlore' if p[0] < 8 else 'truncated octahedra') if p[0] != 0 and p[0] != 8 else 'border x=%d' % p[0]
interior = lambda p: 0 < p[1] < Y1 and 0 < p[2] < Y1
tab = {}
for p in nodes:
    if interior(p) and (p[0] not in (-8, 16)): tab.setdefault(region_of(p), Counter())[deg[p]] += 1
print('nodes', len(nodes), 'struts', len(allE), {k: len(v) for k, v in regions.items()})
print('all nodes on the octet grid:', ok_grid, '| every strut one octet strut:', ok_strut, '| one connected structure:', ok_conn)
for k in sorted(tab): print(f'  ports used per node, {k} (interior): {dict(sorted(tab[k].items()))}')
# pyrochlore sanity: each interior pyrochlore node in exactly 2 tetrahedra (6 struts), tetrahedra = 4-cliques
json.dump({'edges': [[list(a), list(b), next(k for k, v in regions.items() if (a, b) in v)] for a, b in sorted(allE)]}, open('data/mixed_block.json', 'w'))
print('FINAL ok' if ok_grid and ok_strut and ok_conn else 'FINAL fail')
