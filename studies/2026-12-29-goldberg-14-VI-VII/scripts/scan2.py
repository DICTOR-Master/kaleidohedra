"""Step 2 (29 Dec 2026): the row distance D = d^2 varied (Goldberg: "removing a section of a hexagonal prism from the middle of
the polyhedron and normal to a lateral face ... it may be increased or decreased"). In the coordinates (x, Y, Z) the planes of the
rows j = +1, -1 move by D/2 along Y and nothing else changes, so a change of D inserts or removes a section of the prism over the
central hexagon (the section of the cell by its mirror plane Y = 0). Purpose: find the D where the section is gone and test
Goldberg's 14-VII row there (6 hexagons, 6 quadrilaterals, 2 triangles; 3 corners of degree 4, 18 of degree 3; 33 edges)."""
from g14lib import *
ROWS = {'13-III': ((3, 0, 1, 0, 3, 6), (1, 0, 0, 18), 30), '13-III-0': ((0, 0, 4, 0, 3, 6), (1, 0, 3, 12), 27),
        '14-VI': ((0, 0, 8, 0, 6, 0), (0, 0, 0, 24), 36), '14-VII': ((0, 0, 6, 0, 6, 2), (0, 0, 3, 18), 33)}
name = lambda r: next((k for k, v in ROWS.items() if v == r), '?')
def midlen(Vs, F, H):
    """length along Y of the edges parallel to the Y axis (the prism section): set of lengths"""
    out = set()
    for f in F.values():
        for i in range(len(f)):
            a, b = f[i], f[(i + 1) % len(f)]
            if a[0] == b[0] and a[2] == b[2]: out.add(abs(a[1] - b[1]))
    return sorted(out)
for G in [Fr(3, 4), Fr(1, 2), Fr(1, 4)]:
    print('G =', G)
    for D in [Fr(3, 4), Fr(1), Fr(5, 4), Fr(2), Fr(5, 8), Fr(1, 2), Fr(3, 8), Fr(1, 4), Fr(1, 8)]:
        try:
            Vs, F, H, tight = cell(D, G, R=4)
        except AssertionError as e:
            print('  D =', D, 'assert', str(e)[:70]); continue
        r = row(Vs, F); vol = volume(Vs, F)
        print(f'  D = {str(D):4s} row {r} {name(r):8s} volume = 3DG/2: {vol == 3 * D * G / 2}; lengths of edges along Y: {[str(t) for t in midlen(Vs, F, H)]}', flush=True)
