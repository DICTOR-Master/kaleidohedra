# Goldberg p. 326: the 11-faced parts are halves of 16-I by the plane perpendicular to a 2-fold axis (X = 16-I ∩ {x >= 0});
# X has that axis (x) as a 2-fold axis, so every plane through it, y cos b + z sin b = 0, cuts X into two congruent quarters.
# b = 0 gives 8-XXXIV (125-44), b = 45deg gives 8-XXXIII (224-36). Codes for every b, and for the parent with cap 1/3.
import numpy as np
exec(open('x36i.py').read().split("cands = {")[0])
seen = {}
for deg in np.arange(0, 180, 0.25):
    b = np.radians(deg)
    Hq = np.vstack([H16, [[-1, 0, 0, 0]], [[0, -np.cos(b), -np.sin(b), 0]]])
    Q = dedup(verts(Hq)); k = code(Q)[3]
    seen.setdefault(k, []).append(deg)
for k, v in seen.items(): print(k, "b deg from", v[0], "to", v[-1], "(%d of 720)" % len(v))
