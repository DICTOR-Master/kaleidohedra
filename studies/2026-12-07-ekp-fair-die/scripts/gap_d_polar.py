# Gap (d), polar search (DICTO 7 Dec 2026: "polar reverse the dice and the Vacuus-Solids"). With Claude (Anthropic). Float.
# Polarity in the cycle's sphere (radius phi; D0 and I0 polar) turns phi-step PLANES into phi-step CORNERS on the same axes.
# Search: X = convex hull of points on the cycle's axes under Th (five-fold 12, three-fold 8 + 12, two-fold 6 + 24), each orbit absent
# or at phi^k x its base (five-fold: I0 circumradius, three-fold: D0 circumradius, two-fold: midradius phi), k = -1..3.
# Keep X with D0 ⊂ X ⊂ hull(Sunstar), touching both (a D0 corner on X's boundary, an X corner on the hull).
import itertools, numpy as np
from scipy.spatial import ConvexHull
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
RI, RD = np.linalg.norm(I0[0]), np.linalg.norm(D0[0])
AX = {'5f': (ORB['5f'][0], RI), '3f8': (ORB['3f8'][0], RD), '3f12': (ORB['3f12'][0], RD), '2f6': (ORB['2f6'][0], phi), '2f24': (ORB['2f24'][0], phi)}
hits = 0; c = dict(total=0, inhull=0, D0in=0, touchhull=0)
for ks in itertools.product([None, -1, 0, 1, 2, 3], repeat=5):
    pts = [n * b * phi ** k for (name, (ns, b)), k in zip(AX.items(), ks) if k is not None for n in ns]
    if len(pts) < 4: continue
    c['total'] += 1; P = np.array(pts)
    if ((P @ Hn.T) > Hh + 1e-9).any(): continue
    c['inhull'] += 1
    try: h = ConvexHull(P)
    except Exception: continue
    E = h.equations
    if ((D0 @ E[:, :3].T) + E[:, 3] > 1e-9).any(): continue
    c['D0in'] += 1
    tH = ((P[h.vertices] @ Hn.T) > Hh - 1e-9).any(); tD = (np.abs((D0 @ E[:, :3].T) + E[:, 3]) < 1e-9).any()
    if tH: c['touchhull'] += 1
    if tH and tD:
        hits += 1; print('HIT', dict(zip(AX, ks)), f'corners {len(h.vertices)}', flush=True)
print(c, 'hits', hits)
print('FINAL ok' if c['total'] > 0 and len(AX['2f6'][0]) == 6 else 'FINAL FAIL')
