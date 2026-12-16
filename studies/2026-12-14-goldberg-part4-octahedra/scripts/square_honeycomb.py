"""Part IV (16 Dec 2026), DICTO's cross-paper method: Goldberg's "square honeycomb cell" is defined in the dodecahedral paper (1981,
'Honeycomb cells': cubes in layers, each layer's corners over the centres of the squares below, the interfaces corrugated: a 12-faced
space-filler of eight rhombs and four hexagons). Built here: |x|, |y| <= 1, |z| <= H + t (2 - |x| - |y|) (each cap four rhombs, one over
each corner of the square; t > 0 the corrugation). 8-XV, 8-XVI, 8-XVII = quarters by two perpendicular planes through the axis
("through the hexagons", "through edges", "through quadrilaterals and hexagons"): scan the angle a of the planes and (H, t).
Goldberg: 8-XV 1232-1(10) F80 E17; 8-XVI 1214-28 F117 E16; 8-XVII 1412-(12) F55 E18. Float survey. With Claude (Anthropic)."""
import itertools, numpy as np
exec(open('fractions_search2.py').read().split('JOBS = ')[0])
GOLD = {'1232-1(10)': '8-XV', '1214-28': '8-XVI', '1412-(12)': '8-XVII'}
def cellsq(H, t):
    return np.array([(x, y, s * (H + t * (2 - abs(x) - abs(y)))) for x in (-1, 0, 1) for y in (-1, 0, 1) for s in (1, -1)], float)
found = {}
for H in (0.25, 0.5, 1.0, 2.0):
    for t in (0.25, 0.5, 1.0, 2.0):
        C = cellsq(H, t); h = ConvexHull(C); s0 = sig(C[h.vertices])[0]
        for a in np.radians(np.arange(0, 45.01, 0.5)):
            p1 = np.array([np.cos(a), np.sin(a), 0]); p2 = np.array([-np.sin(a), np.cos(a), 0])
            regs = [R for sg in itertools.product((1, -1), repeat=2) for R in [region(h.equations, list(zip(sg, (p1, p2))))] if R is not None]
            for sg in {sig(R)[0] for R in regs}:
                found.setdefault(sg, []).append((H, t, round(np.degrees(a), 1)))
print('cell check (H, t = 1, 1):', sig(cellsq(1, 1)[ConvexHull(cellsq(1, 1)).vertices])[0], '(expect 8 rhombs + 4 hexagons: 4080 read as hexagons 4, quads 8)')
for sg, L in sorted(found.items(), key=lambda kv: -len(kv[1])):
    angs = sorted({x[2] for x in L})
    print(f'{sg}: {len(L)} (H, t, angle) points; angles {angs[0]}..{angs[-1]} ({len(angs)} values){"   <- Goldberg " + GOLD[sg] if sg in GOLD else ""}')
print('survey report (no claim)')
# second reading (16 Dec): quarters by ANY two central planes through the cell's own points (not only through the axis)
found2 = {}
for H in (0.5, 1.0):
    for t in (0.5, 1.0):
        C = cellsq(H, t); h = ConvexHull(C); V = C[h.vertices]
        for ps in plane_sets(V, 4):
            regs = [R for sg in itertools.product((1, -1), repeat=2) for R in [region(h.equations, list(zip(sg, ps)))] if R is not None]
            if len(regs) != 4: continue
            Sg = [sig(R) for R in regs]
            if len(set(Sg)) != 1: continue
            found2.setdefault(Sg[0][0], (H, t, [np.round(p, 3).tolist() for p in ps]))
for sg, v in found2.items():
    print(f'any two planes: {sg} at H, t = {v[0]}, {v[1]}, planes {v[2]}{"   <- Goldberg " + GOLD[sg] if sg in GOLD else ""}')
