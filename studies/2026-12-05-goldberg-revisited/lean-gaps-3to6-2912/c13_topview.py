"""Lean gaps Parts III-VI (29 Dec 2026): top view of one layer of region-R3 cells (8060-(24)) of the 13-I family, for
comparison with Goldberg 1979 Fig. 5 (14-VIII). Upward faces drawn; cells of the layer z = 0 (classes 0 and 2).
usage: c13_topview.py a D out.png. With Claude (Anthropic)."""
import sys
import sympy as sp
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
sys.path.insert(0, '.')
from gen_reg13 import poly_at, xyz, NEAR
H = sp.Rational(1, 2)
a, D = sp.Rational(sys.argv[1]), sp.Rational(sys.argv[2])
vs, inc, fac = poly_at(a, D)
V = [(float(v[0]), float(v[1]), float(v[2])) for v in vs]
edges = set()
for i in range(len(vs)):
    for k in range(i + 1, len(vs)):
        common = [j for j in fac if j in inc[i] and j in inc[k]]
        if len(common) >= 2:
            # edge visible from above if one of its faces points up (or it is a silhouette)
            up = [j for j in common if xyz(j, a)[2] > 0 or NEAR[j] == (0, 0, 0, 1)]
            ver = [j for j in common if xyz(j, a)[2] == 0 and NEAR[j][0] != 0]
            if up or len(ver) > 0: edges.add((i, k, bool(up)))
fig, ax = plt.subplots(figsize=(7, 7))
p = (float(a), float(H - a))
for kcls, rot in ((0, lambda x, y: (x, y)), (2, lambda x, y: (-x, -y))):
    for l in (0,) if len(sys.argv) > 4 else range(-1, 3):
        for m in (0,) if len(sys.argv) > 4 else range(-1, 3):
            for i, k, up in edges:
                (x1, y1), (x2, y2) = rot(V[i][0], V[i][1]), rot(V[k][0], V[k][1])
                ax.plot([x1 + l, x2 + l], [y1 + m, y2 + m], ('k-' if up else 'k:') if kcls == 0 else ('b-' if up else 'b:'), lw=0.8)
ax.set_aspect('equal'); ax.set_xlim(-0.6, 1.6); ax.set_ylim(-0.6, 1.6); ax.axis('off')
ax.set_title(f'13-I family, region t < D < 1/4 + t^2: layer z = 0 from above, a = {a}, h^2 = {D}')
plt.savefig(sys.argv[3], dpi=90, bbox_inches='tight')
print('saved', sys.argv[3])
