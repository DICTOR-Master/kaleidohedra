"""Part IV (16 Dec 2026): 8-XXX, "1/4 of regular hexagonal prism", F50, 18 edges, 3113-(12) (3 triangles, 1 quadrilateral, 1 pentagon,
3 hexagons; 12 corners of degree 3). Not found among central cuts through the prism's own points. Scan: two planes through the centre,
the first vertical at angle t to a vertex direction, the second with normal (sin a cos b, sin a sin b, cos a), on a fine grid; keep 4
congruent parts (same signature and distances). Prism heights H = edge (regular: all edges equal) and others. Float survey. With Claude
(Anthropic)."""
import itertools, numpy as np, os
exec(open('fractions_search2.py').read().split('def plane_sets')[0])
out = {}
for Hh in (0.5, 0.8, 1.0):
    C = np.array([(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), z) for k in range(6) for z in (Hh, -Hh)]); H0 = ConvexHull(C).equations
    for t in np.radians(np.arange(0, 31, 2.5)):
        p1 = np.array([-np.sin(t), np.cos(t), 0])
        for a in np.radians(np.arange(0, 91, 3)):
            for b in np.radians(np.arange(0, 360, 5)):
                p2 = np.array([np.sin(a) * np.cos(b), np.sin(a) * np.sin(b), np.cos(a)])
                if abs(abs(p1 @ p2) - 1) < 1e-9: continue
                regs = [R for sg in itertools.product((1, -1), repeat=2) for R in [region(H0, list(zip(sg, (p1, p2))))] if R is not None]
                if len(regs) != 4: continue
                Sg = [sig(R) for R in regs]
                if len(set(Sg)) != 1: continue
                out.setdefault((Hh, Sg[0][0]), (round(np.degrees(t), 1), round(np.degrees(a), 1), round(np.degrees(b), 1)))
for (Hh, s), v in sorted(out.items()):
    print(f'height 2x{Hh}: {s}  first at t, a, b = {v}{"   <- Goldberg 8-XXX" if s == "3113-(12)" else ""}')
print('survey report (no claim)')
