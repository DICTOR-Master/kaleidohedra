# Decision 2 (12 Dec): the 120 cells of the 600-cell outside the 24 whole Cleo-Icos stars (chosen vertices = an inscribed
# 24-cell, from max_stars.py). Check: these are the cells with no chosen vertex; how they meet (shared faces among them, and
# with the stars); the vertex count round them. Expected (known): removing the 24 vertex stars of an inscribed 24-cell from
# the 600-cell leaves the snub 24-cell, whose cells are 24 icosahedra (the removed stars' links) and 120 tetrahedra;
# the pilot reports how the 120 left tetrahedra are joined (control: face count 2 x shared + with stars = 4 x 120). With Claude (Anthropic).
import itertools, sys, numpy as np, networkx as nx
sys.argv = [sys.argv[0]]
src = open(__file__.replace('leftover.py', 'pilot_stars.py')).read()
g = {}; exec(src[:src.index('OK = []')], g)
V = g['poly600'](); C, A, e = g['cells'](V)
G = nx.Graph(); G.add_nodes_from(range(len(V)))
for i, j in itertools.combinations(range(len(V)), 2):
    if not A[i, j]: G.add_edge(i, j)
S, _ = nx.max_weight_clique(G, weight=None); S = set(S)
left = [t for t in C if not (set(t) & S)]
one = [t for t in C if len(set(t) & S) == 1]
verts = set(itertools.chain.from_iterable(left))
faceadj = sum(1 for a, b in itertools.combinations(left, 2) if len(set(a) & set(b)) == 3)
per_vertex = sorted(set(sum(1 for t in left if v in t) for v in verts))
# faces of left cells shared with star cells
shared_star = sum(1 for a in left for b in one if len(set(a) & set(b)) == 3)
print(f'cells: {len(one)} in whole stars, {len(left)} left; cells with 2+ chosen vertices: {len(C) - len(one) - len(left)}')
print(f'left cells use {len(verts)} vertices (the 96 outside the 24-cell), {per_vertex} left cells at each')
print(f'face-sharing pairs among the left cells: {faceadj}; faces shared with star cells: {shared_star} (4 x {len(left)} = {4 * len(left)})')
L = nx.Graph(); L.add_nodes_from(range(len(left)))
for i, j in itertools.combinations(range(len(left)), 2):
    if len(set(left[i]) & set(left[j])) == 3: L.add_edge(i, j)
comps = sorted((len(c) for c in nx.connected_components(L)), reverse=True)
from collections import Counter
deg = Counter(d for _, d in L.degree())
shapes = Counter((len(c), L.subgraph(c).number_of_edges()) for c in nx.connected_components(L))
print('left-cell face graph: components (cells, shared faces) ->', dict(shapes), '; degrees', dict(deg))
ok = len(one) == 480 and len(left) == 120 and len(verts) == 96 and 2 * faceadj + shared_star == 4 * len(left)
print('FINAL ok' if ok else 'FINAL FAIL')
