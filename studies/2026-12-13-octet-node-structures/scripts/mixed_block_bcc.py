# The CUBOCTAHEDRAL-FACE node (DICTO 13 Dec: "ON THE FACES ... the dual of the RD face sphere"): 14 ports = 6 cube axes
# (square faces) + 8 body diagonals (triangle faces) = the directions of the RD's 14 corners. Grid: bcc, scaled by 2 = integer
# points with all three coordinates of one parity. Struts: AXIS (+-2,0,0) etc. (length 2), DIAGONAL (+-1,+-1,+-1) (length sqrt3).
# Regions along x: CUBES (axis struts on the even points), RD HONEYCOMB (RDs centred on fcc points {even, sum = 0 mod 4},
# corners centre + (+-2,0,0)perm and centre + (+-1,+-1,+-1); edges = diagonal struts), TETRAHEDRAL (all struts of both kinds:
# the bcc tetrahedral honeycomb, 4 diagonal + 2 axis edges per tetrahedron). Exact integer checks. With Claude (Anthropic).
import itertools, json
from collections import Counter
AX = [p for v in [(2, 0, 0), (-2, 0, 0)] for p in set(itertools.permutations(v))]
DG = list(itertools.product((1, -1), repeat=3)); PORTS = set(AX) | set(DG); assert len(PORTS) == 14
on_grid = lambda p: len({c % 2 for c in p}) == 1
Y1 = 8
inbox = lambda p, lo, hi: lo <= p[0] <= hi and 0 <= p[1] <= Y1 and 0 <= p[2] <= Y1
edge = lambda a, b: (min(a, b), max(a, b))
add = lambda a, s: tuple(a[i] + s[i] for i in range(3))
regions = {}
ev = [p for p in itertools.product(range(-8, 1), range(0, Y1 + 1), range(0, Y1 + 1)) if all(c % 2 == 0 for c in p)]
E = set(ev); regions['cubes'] = {edge(a, add(a, s)) for a in ev for s in AX if add(a, s) in E}
rd = set()
for c in itertools.product(range(-2, 14, 2), range(-2, 12, 2), range(-2, 12, 2)):
    if sum(c) % 4: continue
    tips = [add(c, s) for s in AX]; mids = [add(c, s) for s in DG]
    for t in tips:
        for m in mids:
            if sum(abs(t[i] - m[i]) for i in range(3)) == 3 and all(abs(t[i] - m[i]) == 1 for i in range(3)):
                if inbox(t, 0, 8) and inbox(m, 0, 8): rd.add(edge(t, m))
regions['RD honeycomb'] = rd
pts = [p for p in itertools.product(range(8, 17), range(0, Y1 + 1), range(0, Y1 + 1)) if on_grid(p)]
P = set(pts); regions['tetrahedral'] = {edge(a, add(a, s)) for a in pts for s in PORTS if add(a, s) in P}
allE = set().union(*regions.values()); nodes = {p for e in allE for p in e}
ok_grid = all(on_grid(p) for p in nodes)
ok_strut = all(tuple(b[i] - a[i] for i in range(3)) in PORTS for a, b in allE)
adj = {p: set() for p in nodes}
for a, b in allE: adj[a].add(b); adj[b].add(a)
seen, st = set(), [next(iter(nodes))]
while st:
    p = st.pop()
    if p in seen: continue
    seen.add(p); st.extend(adj[p] - seen)
ok_conn = len(seen) == len(nodes)
interior = lambda p: 0 < p[1] < Y1 and 0 < p[2] < Y1 and p[0] not in (-8, 16)
reg = lambda p: 'border x=%d' % p[0] if p[0] in (0, 8) else ('cubes' if p[0] < 0 else 'RD honeycomb' if p[0] < 8 else 'tetrahedral')
tab = {}
for p in nodes:
    if interior(p):
        na = sum(1 for q in adj[p] if tuple(q[i] - p[i] for i in range(3)) in AX); nd = len(adj[p]) - na
        tab.setdefault(reg(p), Counter())[(na, nd)] += 1
print('nodes', len(nodes), 'struts', len(allE), {k: len(v) for k, v in regions.items()})
print('all nodes on the bcc grid:', ok_grid, '| every strut an axis or diagonal strut:', ok_strut, '| one connected structure:', ok_conn)
for k in sorted(tab): print(f'  (axis ports, diagonal ports) per node, {k}: {dict(sorted(tab[k].items()))}')
json.dump({'edges': [[list(a), list(b), next(k for k, v in regions.items() if (a, b) in v)] for a, b in sorted(allE)]}, open('data/mixed_block_bcc.json', 'w'))
print('FINAL ok' if ok_grid and ok_strut and ok_conn else 'FINAL fail')
