# Structure of each section (20 Dec 2026, with Claude (Anthropic)): for each solid and n, where the islands lie (inside a hole of
# the largest component, or outside its outline), whether the core (origin) lies in the largest component, and short edges near
# unidentified corners. Reads rings.json.
import json, numpy as np
from shapely.geometry import Polygon, Point
R = json.load(open('rings.json'))
for nm, v in R.items():
    for r in v['rings']:
        main = Polygon(r['main_xy']); filled = Polygon(main.exterior)
        ins = sum(1 for i in r['islands'] if filled.contains(Polygon(i['xy']).representative_point()))
        out = len(r['islands']) - ins
        core_in_main = main.buffer(1e-9).contains(Point(0, 0))
        P = np.array([c['xy'] for c in r['corners']]); L = np.linalg.norm(np.roll(P, -1, 0) - P, axis=1)
        print(f"{nm} n={r['n']}: islands inside the outline {ins}, outside {out}; core in largest component {core_in_main}; "
              f"shortest outline edge {L.min():.3g}; outline extent {np.ptp(P,0).max():.3g}")
