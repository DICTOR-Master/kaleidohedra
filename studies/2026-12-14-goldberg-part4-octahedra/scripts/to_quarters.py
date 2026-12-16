"""Part IV (16 Dec 2026): 8-XV, 8-XVI, 8-XVII, "1/4 of square honeycomb" cut through hexagons / through edges / through quadrilaterals
and hexagons. Reading: the square honeycomb = the truncated octahedra seen along a 4-fold axis; a quarter = the cell cut by two
perpendicular planes through that axis at angle t (the four quarters are carried to each other by the quarter turn, so congruent for
every t). Scan t; print signatures. Goldberg: 8-XV 1232-1(10), 8-XVI 1214-28, 8-XVII 1412-(12). Float survey. With Claude (Anthropic)."""
import itertools, numpy as np
exec(open('fractions_search2.py').read().split('def plane_sets')[0])
C = cell('TO'); H0 = ConvexHull(C).equations; prev = None
for t in np.radians(np.arange(0, 90.01, 0.5)):
    p1 = np.array([np.cos(t), np.sin(t), 0]); p2 = np.array([-np.sin(t), np.cos(t), 0])
    regs = [R for sg in itertools.product((1, -1), repeat=2) for R in [region(H0, list(zip(sg, (p1, p2))))] if R is not None]
    S = {sig(R)[0] for R in regs}
    if S != prev: print(f't = {np.degrees(t):5.1f} deg: {sorted(S)}', flush=True); prev = S
print('survey report (no claim)')
