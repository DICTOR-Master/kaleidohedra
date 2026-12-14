"""DICTO 14 Dec 2026: "I was also looking for the elusive connection of icosahedra". Known (Laves; Frank & Kasper 1958-59): in the
C15 Laves phase MgCu2 the Mg atoms form a diamond net, the Cu atoms a pyrochlore (16d), and every Cu has 12 neighbours (6 Cu, 6 Mg)
at the corners of an icosahedron. Exact check (with Claude (Anthropic)) that the TO honeycomb holds this arrangement: doubled
coordinates; TO centres 2c (c bcc), classes A..D (four_diamonds.py); hexagon centres = all-odd triples. Mg = TO centres of the AB
diamond; Cu = hexagon centres of the CD pairing (the 16d pyrochlore relative to that diamond; the AB hexagons are its bond midpoints,
16c). For one Cu: its 6 nearest Cu and 6 nearest Mg; the hull of these 12 is combinatorially an icosahedron (20 triangles, 5 at
each corner); squared distances reported (Cu-Cu and Cu-Mg, ideal C15 ratio 8 : 11). Control: Cu taken as the AB hexagon centres
(16c, bond midpoints) must not give an icosahedron."""
import itertools, sys
import numpy as np
from scipy.spatial import ConvexHull
CTRL = len(sys.argv) > 1
def cls(c):
    if all(x % 2 == 0 for x in c): return 'A' if sum(c) % 4 == 0 else 'C'
    return 'B' if sum(c) % 4 == 3 else 'D'
R = 6
cells = [c for c in itertools.product(range(-R, R + 1), repeat=3) if len({x % 2 for x in c}) == 1]
Mg = [tuple(2 * x for x in c) for c in cells if cls(c) in 'AB']
pair = 'AB' if CTRL else 'CD'
Cu = set()
for c in cells:
    for d in itertools.product((1, -1), repeat=3):
        n = tuple(a + b for a, b in zip(c, d))
        if n in cells and {cls(c), cls(n)} == set(pair): Cu.add(tuple(a + b for a, b in zip(c, n)))
d2 = lambda a, b: sum((x - y) ** 2 for x, y in zip(a, b))
o = min(Cu, key=lambda p: d2(p, (0, 0, 0)))
cu = sorted((d2(o, p), p) for p in Cu if p != o)[:6]; mg = sorted((d2(o, p), p) for p in Mg)[:6]
print('Cu at', o, '| 6 nearest Cu, squared distances', sorted({d for d, _ in cu}), '| 6 nearest Mg', sorted({d for d, _ in mg}),
      '| next Cu / Mg beyond:', sorted((d2(o, p) for p in Cu if p != o))[6], sorted(d2(o, p) for p in Mg)[6])
P = np.array([p for _, p in cu + mg], float) - np.array(o, float)
hull = ConvexHull(P)
tri = {tuple(sorted(s)) for s in hull.simplices}
# merge coplanar triangles (exactly: integer normals) to count true faces
faces = {}
Pi = [tuple(int(v) for v in np.round(p)) for p in P]
def nrm(t):
    a, b, c = (np.array(Pi[i]) for i in t); n = np.cross(b - a, c - a); g = np.gcd.reduce(np.abs(n)); n = tuple(n // g); off = int(np.dot(n, a)); return n, off
for t in tri: faces.setdefault(nrm(t), set()).update(t)
# exact certificate: every face plane (integer normal n, offset off) has all 12 points on one side, and holds exactly its corners
cert = all((all(sum(a * b for a, b in zip(n, q)) <= off for q in Pi) or all(sum(a * b for a, b in zip(n, q)) >= off for q in Pi))
           and {i for i, q in enumerate(Pi) if sum(a * b for a, b in zip(n, q)) == off} == v for (n, off), v in faces.items())
print('hull certified exactly (integers):', cert)
sizes = sorted(len(v) for v in faces.values()); deg = [sum(1 for v in faces.values() if i in v) for i in range(12)]
ico = cert and len(faces) == 20 and set(sizes) == {3} and set(deg) == {5}
print('hull of the 12 neighbours: faces', len(faces), 'face sizes', sorted(set(sizes)), 'faces at each corner', sorted(set(deg)), '-> icosahedron:', ico)
print('FINAL ok' if ico != CTRL else 'FINAL FAIL')
