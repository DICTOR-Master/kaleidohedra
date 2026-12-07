# Diagnostic for gap_d_vacuus.py: how many hulls P pass each condition. With Claude (Anthropic).
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
c = dict(total=0, D0in=0, bounded=0, inhull=0, touchhull=0)
for ks in itertools.product([None, 0, 1, 2], repeat=5):
    use = [(name, ORB[name][0], ORB[name][1] * phi ** k) for name, k in zip(ORB, ks) if k is not None]
    if not use: continue
    c['total'] += 1
    N = np.vstack([n for _, n, _ in use]); d = np.concatenate([[h] * len(n) for _, n, h in use])
    if ((D0 @ N.T) > d + 1e-9).any(): continue
    c['D0in'] += 1
    try: V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    except Exception: continue
    if not np.isfinite(V).all() or np.abs(V).max() > 50: continue
    c['bounded'] += 1
    if ((V @ Hn.T) > Hh + 1e-9).any(): continue
    c['inhull'] += 1
    if ((V @ Hn.T) > Hh - 1e-9).any(): c['touchhull'] += 1; print('touching hull:', dict(zip(ORB, ks)))
print(c); print('FINAL ok' if c['total'] == 4 ** 5 - 1 else 'FINAL FAIL')
