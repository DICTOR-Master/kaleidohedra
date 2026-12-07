# Positive control for gap_d_seed.py: the known fit of gap (d), the octahedron |x|+|y|+|z| <= 3 (three-fold planes at (3/phi^2) x I0's
# inradius, off the ladder), must pass the same tests (D0 inside touching, inside the hull touching). With Claude (Anthropic).
import numpy as np
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
N = ORB['3f8'][0]; d = np.full(len(N), rI * 3 / phi ** 2)
from scipy.spatial import HalfspaceIntersection
V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
inD = not ((D0 @ N.T) > d + 1e-9).any(); inH = not ((V @ Hn.T) > Hh + 1e-9).any()
tD = ((D0 @ N.T) > d - 1e-9).any(); tH = ((V @ Hn.T) > Hh - 1e-9).any()
print('octahedron |x|+|y|+|z|<=3:', 'D0 inside', inD, 'touch', tD, '| inside hull', inH, 'touch', tH, '| plane distance', d[0], '=', 3 ** .5)
print('FINAL ok' if inD and inH and tD and tH and abs(d[0] - 3 ** .5) < 1e-9 else 'FINAL FAIL (control not found)')
