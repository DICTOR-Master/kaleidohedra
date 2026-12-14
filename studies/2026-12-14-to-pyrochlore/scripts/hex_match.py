"""DICTO 14 Dec 2026: "the thought came from the scale seeming similar for the hexagon basis of the TO and the known pyrochlore network".
Exact test (with Claude (Anthropic)), doubled integer coordinates, octet strut = (2,2,0) type. Pyrochlore: diamond sites A (coordinates
multiples of 4, sum = 0 mod 8) and B = A + (2,2,2); pyrochlore points = bond midpoints A + d, d in (1,1,1) with an even number of minus
signs; pyrochlore edges = pairs of points at octet-strut distance in a common tetrahedron. TO honeycomb: TO corners perms(0,+-2,+-4),
centres (8Z)^3 U (8Z+4)^3, translated by every t with odd coordinates mod 8 (so corners can land on pyrochlore points). For each t: per
TO, how many of its 8 hexagons are pyrochlore hexagons (six corners pyrochlore points, six edges pyrochlore edges), and how many of its
36 edges / 24 corners are pyrochlore. Prints the distinct outcomes."""
import itertools
R = 20
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
EV = [d for d in itertools.product((1, -1), repeat=3) if d.count(-1) % 2 == 0]
A = [a for a in itertools.product(range(-R, R + 1, 4), repeat=3) if sum(a) % 8 == 0]
PP = set(); PE = set()
for a in A:
    pts = [add(a, d) for d in EV]; PP |= set(pts)
    PE |= {frozenset(e) for e in itertools.combinations(pts, 2)}
    b = add(a, (2, 2, 2)); ptsb = [add(b, tuple(-x for x in d)) for d in EV]; PP |= set(ptsb)
    PE |= {frozenset(e) for e in itertools.combinations(ptsb, 2)}
STRUT = {tuple(s * v for s, v in zip(sg, perm)) for perm in set(itertools.permutations((2, 2, 0))) for sg in itertools.product((1, -1), repeat=3)}
assert all(sub(*tuple(e)) in STRUT for e in PE)
TOC = sorted({tuple(s * v for s, v in zip(sg, perm)) for perm in set(itertools.permutations((0, 2, 4))) for sg in itertools.product((1, -1), repeat=3)})
TOE = [frozenset((a, b)) for a, b in itertools.combinations(TOC, 2) if sub(a, b) in STRUT]
HEX = []
for n in itertools.product((1, -1), repeat=3):
    h = [p for p in TOC if sum(x * y for x, y in zip(p, n)) == 6]; assert len(h) == 6; HEX.append(h)
centres = [c for c in itertools.product(range(-8, 9, 4), repeat=3) if len({x % 8 for x in c}) == 1]
out = {}
for t in itertools.product((1, 3, 5, 7), repeat=3):
    res = []
    for c in centres:
        o = add(c, t); C = [add(o, p) for p in TOC]
        nh = sum(all(add(o, p) in PP for p in h) and all(frozenset((add(o, p), add(o, q))) in PE for p, q in itertools.combinations(h, 2) if sub(p, q) in STRUT) for h in HEX)
        ne = sum(frozenset(add(o, p) for p in e) in PE for e in TOE); nc = sum(p in PP for p in C)
        res.append((nh, ne, nc))
    key = tuple(sorted(set(res))); out.setdefault(key, []).append(t)
for k, ts in sorted(out.items(), key=lambda kv: -max(x[0] for x in kv[0])):
    print('per-TO (hexagons on pyrochlore hexagons, edges on pyrochlore, corners on pyrochlore):', k, ' translations:', len(ts), 'e.g.', ts[0])
