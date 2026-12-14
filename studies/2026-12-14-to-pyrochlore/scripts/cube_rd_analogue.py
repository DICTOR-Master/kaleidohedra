"""DICTO 14 Dec 2026: "maybe there is a cubic/RD equivalent of pyrochlore". Exact integers (with Claude (Anthropic)).
CUBE: cube honeycomb, centres Z^3, two parity classes; class even links through faces +x,+y,+z, class odd through -x,-y,-z (the
cube's analogue of 'alternate hexagons': three faces round one corner). Checks: each cube 3 links, chosen from both ends; the
components lie in the planes x+y+z in {2k, 2k+1}; each component is the honeycomb net (degree 3, all shortest cycles hexagons);
the shared-face centres form a kagome: each in exactly two triangles (the three face centres of one cube), triangles regular,
sharing corners only, in one plane.
RD: RD honeycomb, centres fcc (even coordinate sum), face neighbours (+-1,+-1,0). (a) no four face normals of an RD point to a regular
tetrahedron (so no diamond net through faces); (b) RDs on the pyrochlore points (fcc of spacing 4 + basis 0,(1,1,0),(1,0,1),(0,1,1))
linked through shared faces: each RD 6 links; the RDs form corner-sharing regular tetrahedra, each RD in exactly two; (c) the other
half of the RDs is a second pyrochlore (the translate by (2,0,0)... found by search), and the two together are all RDs."""
import itertools
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); d2 = lambda a, b: sum((x - y) ** 2 for x, y in zip(a, b))
ok = True
# ---- CUBE
N = 6; E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
dirs = lambda c: E3 if sum(c) % 2 == 0 else [tuple(-x for x in e) for e in E3]
pts = list(itertools.product(range(-N, N + 1), repeat=3)); inner = [c for c in pts if max(map(abs, c)) <= N - 2]
links = {frozenset((c, add(c, d))) for c in inner for d in dirs(c)}
cons = all(tuple(-x for x in d) in dirs(add(c, d)) for c in inner for d in dirs(c))
plane = all(min(sum(a) for a in l) // 2 == max(sum(a) for a in l) // 2 for l in links)
adj = {}
for l in links:
    a, b = tuple(l); adj.setdefault(a, set()).add(b); adj.setdefault(b, set()).add(a)
def girth(v):
    from collections import deque
    dist = {v: 0}; par = {v: None}; q = deque([v]); best = 99
    while q:
        u = q.popleft()
        for w in adj[u]:
            if w not in dist: dist[w] = dist[u] + 1; par[w] = u; q.append(w)
            elif par[u] != w: best = min(best, dist[u] + dist[w] + 1)
    return best
core = [c for c in inner if max(map(abs, c)) <= N - 4]
deg3 = all(len(adj[c]) == 3 for c in core); g6 = all(girth(c) == 6 for c in core)
mid = lambda a, b: add(a, b)                                     # 2 x midpoint
tris = [frozenset(mid(c, add(c, d)) for d in dirs(c)) for c in inner]
reg = all(len({d2(a, b) for a, b in itertools.combinations(t, 2)}) == 1 for t in tris)
cnt = {}
for t in tris:
    for p in t: cnt[p] = cnt.get(p, 0) + 1
two = all(cnt[p] == 2 for p in cnt if max(map(abs, p)) <= 2 * (N - 4))
flat = all(len({sum(p) for p in t}) == 1 for t in tris)
print('CUBE: links consistent', cons, '| each cube 3 links', deg3, '| components in layers x+y+z = 2k, 2k+1', plane,
      '| shortest cycles hexagons', g6, '| face centres: regular triangles', reg, ', each in two', two, ', triangles flat', flat)
ok &= cons and deg3 and plane and g6 and reg and two and flat
# ---- RD
S = sorted({tuple(s * v for s, v in zip(sg, p)) for p in set(itertools.permutations((1, 1, 0))) for sg in itertools.product((1, -1), repeat=3)})
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
tet = any(all(dot(a, b) * 3 == -2 for a, b in itertools.combinations(q, 2)) for q in itertools.combinations(S, 4))
print('RD: four face normals pointing to a regular tetrahedron exist:', tet)
ok &= not tet
M = 10; fcc = [p for p in itertools.product(range(-M, M + 1), repeat=3) if sum(p) % 2 == 0]
BAS = [(0, 0, 0), (1, 1, 0), (1, 0, 1), (0, 1, 1)]
def pyro(shift):
    return {p for p in fcc if any(all((x - s - b) % 4 == 0 for x, s, b in zip(p, shift, bb)) or
            (all((x - s - b) % 2 == 0 for x, s, b in zip(p, shift, bb)) and sum((x - s - b) // 2 for x, s, b in zip(p, shift, bb)) % 2 == 0)
            for bb in BAS)}
def check(P, name):
    inn = [p for p in P if max(map(abs, p)) <= M - 3]
    deg = all(sum(add(p, s) in P for s in S) == 6 for p in inn)
    T = set()
    for p in inn:
        nb = [add(p, s) for s in S if add(p, s) in P]
        for q in itertools.combinations(nb, 3):
            if all(d2(a, b) == 2 for a, b in itertools.combinations(q, 2)): T.add(frozenset((p,) + q))
    c = {}
    for t in T:
        for p in t: c[p] = c.get(p, 0) + 1
    two = all(c.get(p) == 2 for p in P if max(map(abs, p)) <= M - 5)
    share = all(len(a & b) <= 1 for a, b in itertools.combinations(T, 2))
    print(f'RD {name}: each RD 6 face links {deg}; RDs in corner-sharing regular tetrahedra, each RD in exactly two {two}; share corners only {share}')
    return deg and two and share
P1 = pyro((0, 0, 0)); ok &= check(P1, 'on the pyrochlore points')
rest = set(fcc) - P1
P2 = next((pyro(t) for t in itertools.product(range(4), repeat=3) if sum(t) % 2 == 0 and pyro(t) == rest), None)
print('RD: the other half of the RDs is a translated pyrochlore:', P2 is not None)
ok &= P2 is not None and check(P2, 'complement')
print('FINAL ok' if ok else 'FAIL')
