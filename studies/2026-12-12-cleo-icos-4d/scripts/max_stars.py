# Largest number of whole vertex stars in the 600-cell: vertices pairwise not in a common cell = pairwise not adjacent (in the
# 600-cell any two vertices of a cell are joined by an edge), so a maximum independent set of the edge graph (exact, by
# maximum clique of the complement, networkx). Each whole star is 20 cut pieces round a kept vertex (a Cleo-Icos cluster in
# 4D). Also reported: cells left over. With Claude (Anthropic).
import itertools, sys, numpy as np, networkx as nx
sys.argv = [sys.argv[0]]
src = open(__file__.replace('max_stars.py', 'pilot_stars.py')).read()
g = {}; exec(src[:src.index('OK = []')], g)
V = g['poly600'](); C, A, e = g['cells'](V)
G = nx.Graph(); G.add_nodes_from(range(len(V)))
for i, j in itertools.combinations(range(len(V)), 2):
    if not A[i, j]: G.add_edge(i, j)   # complement graph
best, _ = nx.max_weight_clique(G, weight=None)
S = sorted(best); covered = sum(1 for t in C if any(v in S for v in t))
F = np.array([[float(x) for x in v] for v in V])
print('maximum number of whole stars (independent set):', len(S), '; cells in them', 20 * len(S), 'of', len(C), '; cells left', len(C) - covered)
print('distances between chosen vertices:', sorted(set(np.round([np.linalg.norm(F[a] - F[b]) for a, b in itertools.combinations(S, 2)], 6))))
print('chosen:', S)
print('FINAL ok' if covered == 20 * len(S) else 'FINAL FAIL')
