# PET build sheet (DICTO 12 Dec: "make the PET build sheet with longer struts not 3 nodes in a stretch"): the regular
# heptahedron (regular tetrahedron with three corners cut at 1/3; Conway and Torquato's piece) in DICTO's octet PET system.
# Corners on the fcc lattice, every edge along one of the 12 octet directions; lengths L (one bottle strut) or 2L (a long
# strut). Nodes = his 12-cap rhombic-dodecahedron nodes (one cap per octet direction). With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
A, B, C, D = [np.array(v, float) for v in ((0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3))]
outer = [B, C, D]
cut = {}
for i, X in enumerate(outer):
    for j, Y in enumerate([A] + [o for o in outer if o is not X]):
        cut[(i, j)] = X + (Y - X) / 3          # j = 0: towards A (end of a long edge); j = 1, 2: towards the other outer corners
nodes = [A]
for i in range(3): nodes += [cut[(i, 0)], cut[(i, 1)], cut[(i, 2)]]
key = lambda p: tuple(np.round(p, 6))
idx = {key(p): n + 1 for n, p in enumerate(nodes)}
edges = []
for i in range(3): edges.append((A, cut[(i, 0)], 'long'))
for i in range(3):
    a, b, c = cut[(i, 0)], cut[(i, 1)], cut[(i, 2)]
    edges += [(a, b, 'short'), (a, c, 'short'), (b, c, 'short')]
# middle thirds: cut point of X towards Y with cut point of Y towards X
def towards(i, Y):
    X = outer[i]
    for j in (1, 2):
        if np.allclose(cut[(i, j)], X + (Y - X) / 3): return cut[(i, j)]
for i, k in ((0, 1), (0, 2), (1, 2)): edges.append((towards(i, outer[k]), towards(k, outer[i]), 'short'))
L = 2 ** .5
octet = [np.array(v, float) for v in set(itertools.permutations((1, 1, 0))) | set(itertools.permutations((1, -1, 0))) | set(itertools.permutations((-1, -1, 0)))]
octet = [v for v in octet]; assert len(octet) == 12
for a, b, kind in edges:
    d = (b - a) / np.linalg.norm(b - a)
    assert any(np.allclose(d, o / L) for o in octet), ('not octet', a, b)
    assert abs(np.linalg.norm(b - a) - (2 * L if kind == 'long' else L)) < 1e-9
nl = sum(1 for e in edges if e[2] == 'long'); ns = len(edges) - nl
def dname(v): return '(' + ', '.join({1: '+1', -1: '−1', 0: '0'}[int(round(x))] for x in v) + ')'
rows = []
for n, p in enumerate(nodes, 1):
    ds = []
    for a, b, kind in edges:
        if np.allclose(a, p): q = b
        elif np.allclose(b, p): q = a
        else: continue
        d = (q - p) / np.linalg.norm(q - p) * L
        ds.append((idx[key(q)], kind, dname(d), d))
    angs = sorted({int(round(np.degrees(np.arccos(np.clip(u[3] @ v[3] / 2, -1, 1))))) for u, v in itertools.combinations(ds, 2)})
    rows.append((n, ds, angs))
fig = plt.figure(figsize=(15, 8.2))
ax = fig.add_axes([0.0, 0.05, 0.5, 0.9], projection='3d')
for a, b, kind in edges:
    ax.plot(*zip(a, b), color='#7a4b1e' if kind == 'long' else '#3f8f6b', lw=6 if kind == 'long' else 3.5, solid_capstyle='round')
P = np.array(nodes); ax.scatter(*P.T, s=220, c='#f3ecd8', edgecolors='#333333', linewidths=1.2, depthshade=False)
cen = P.mean(0)
for n, p in enumerate(nodes, 1):
    off = (p - cen); off = off / (np.linalg.norm(off) + 1e-9) * 0.32
    ax.text(*(p + off), str(n), fontsize=12, weight='bold', zorder=10, bbox=dict(boxstyle='round,pad=0.15', fc='white', ec='#999999', lw=0.5))
span = np.ptp(P, axis=0).max() * 0.6
ax.set_xlim(cen[0] - span, cen[0] + span); ax.set_ylim(cen[1] - span, cen[1] + span); ax.set_zlim(cen[2] - span, cen[2] + span)
ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()
def score(el, az):
    e, a = np.radians(el), np.radians(az)
    v = np.array([np.cos(e) * np.cos(a), np.cos(e) * np.sin(a), np.sin(e)])
    u1 = np.cross(v, [0, 0, 1]); u1 /= np.linalg.norm(u1); u2 = np.cross(v, u1)
    Q = np.array([[p_ @ u1, p_ @ u2] for p_ in nodes]); m = 1e9
    for i, j in itertools.combinations(range(len(Q)), 2): m = min(m, np.linalg.norm(Q[i] - Q[j]))
    for a_, b_, _ in edges:
        A2, B2 = np.array([a_ @ u1, a_ @ u2]), np.array([b_ @ u1, b_ @ u2])
        for i, q in enumerate(Q):
            if np.allclose(nodes[i], a_) or np.allclose(nodes[i], b_): continue
            t_ = np.clip((q - A2) @ (B2 - A2) / ((B2 - A2) @ (B2 - A2)), 0, 1); m = min(m, np.linalg.norm(q - (A2 + t_ * (B2 - A2))))
    return m
best = max(((score(el, az), el, az) for el in range(-60, 61, 4) for az in range(0, 360, 4)))
print('view', best)
ax.view_init(best[1], best[2])
t = fig.add_axes([0.5, 0.03, 0.5, 0.94]); t.axis('off')
lines = [('The regular heptahedron in the octet PET system', 15, 'bold'),
         (f'{len(nodes)} rhombic-dodecahedron cap nodes, {ns} short struts (one bottle unit, L)', 11, 'normal'),
         (f'and {nl} long struts (2L, brown): the three edges from the kept corner, node 1.', 11, 'normal'),
         ('Every strut runs along one of the 12 octet directions, so it goes into one of the', 11, 'normal'),
         ('12 caps of a node. Directions in the cube frame: (+1, +1, 0) etc.', 11, 'normal'), ('', 8, 'normal'),
         ('node   strut to node (kind, direction from this node)            angles between its struts', 10, 'bold')]
for n, ds, angs in rows:
    s = ', '.join(f'{q} ({"2L" if k == "long" else "L"}, {dn})' for q, k, dn, _ in ds)
    lines.append((f'{n:>3}    {s}    {"/".join(str(a) + "°" for a in angs)}', 9.5, 'normal'))
lines += [('', 8, 'normal'),
          ('Order: node 1 with its three long struts (60° apart: the tetrahedron corner);', 11, 'normal'),
          ('then at each long end (nodes 2, 5, 8) a small triangle of three short struts;', 11, 'normal'),
          ('then the three short struts joining the triangles (the hexagon face).', 11, 'normal'),
          ('On a node, caps on rhombi sharing an edge are 60° apart, across a 4-way corner 90°,', 11, 'normal'),
          ('opposite 180°. Faces: 3 triangles, 3 pentagons, 1 hexagon. It fills space with copies', 11, 'normal'),
          ('of itself and its point reflection (Conway and Torquato), all inside the octet truss.', 11, 'normal'),
          ('With Claude (Anthropic). DICTO', 9, 'normal')]
y = 0.98
for s, size, wgt in lines:
    t.text(0.0, y, s, fontsize=size, weight=wgt, color='#222222', va='top', family='DejaVu Sans Mono' if size == 9.5 else None); y -= 0.034 if s else 0.016
fig.savefig(sys.argv[1], dpi=150, bbox_inches='tight'); print('saved', len(nodes), 'nodes', ns, 'short', nl, 'long')
