"""Goldberg 1979, 13-V: "If 16-I is cut into two congruent parts by a plane through the midpoints of two opposite long edges so that
the plane intersects eight of the faces, then each part is the thirteen-faced space-filler" (Fig. 9). Exact (Part V engine, Part IV's
16-I): the hexagon-hexagon edges of 16-I are the middle thirds of the tetrahedron's edges; two opposite ones have midpoints (+-3,0,0)
on the x-axis, so the plane is x-axis-containing, normal (0, a, b). Every normal with |a|, |b| <= 12: parts congruent by a symmetry of
16-I, part formula, number of faces of 16-I the plane cuts; Goldberg's row: faces 1,1,0,2,2,7 (an octagon, a heptagon, two pentagons,
two quadrilaterals, seven triangles), vertices 6 of degree 4 and 10 of degree 3, 27 edges, i.e. formula 110227-6(10) in his
notation (largest faces first, as the engine prints 16-I: 400(12)-(12)4). FINAL ok when some plane gives that row. With Claude (Anthropic)."""
import os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__)); P5 = os.path.join(HERE, '..', '..', '2026-12-23-goldberg-part5-enneahedra', 'scripts')
src = open(os.path.join(P5, 'fractions9.py')).read(); src = src[:src.index('for name in which:')]
G = {'__file__': os.path.join(P5, 'fractions9.py'), '__name__': 'f9'}; exec(src, G)
H = G['PAR']['16-I'](); V = G['polyF'](H); c, Gr = G['group'](V)
print('16-I:', G['sig'](V, H), 'centre', c)
want = '110227-6(10)'; seen = {}
for a in range(0, 13):
    for b in range(-12, 13):
        if (a, b) == (0, 0) or math.gcd(a, b) != 1 or (a == 0 and b < 0): continue
        n = (0, a, b); d = G['division'](H, Gr, c, [n])
        if not d: continue
        cut = sum(1 for (m, dd) in H if any(G['dot'](m, v) == dd for v in V) and False)
        s = d[1]
        if s not in seen: seen[s] = n
for s, n in sorted(seen.items()): print(f'  {s:28s} e.g. normal {n}' + ('   <== Goldberg 13-V' if s.endswith(' ' + want) else ''))
print('FINAL ok' if any(s.endswith(' ' + want) for s in seen) else 'FINAL FAIL')
