# Rim node as a patch of a rhombic-triacontahedron cap node: 30 caps = 30 two-fold directions (faces of the RT), adjacent
# faces 36 deg apart. Sockets needed: blue H, P1, P2 (faces) and red (a five-fold corner; its cap seats in the hollow of the 5
# faces round that corner). Smallest connected set of faces containing the 3 blue faces and the 5 faces round the red corner
# (Steiner tree by brute force), and its symmetry.
import itertools, numpy as np, networkx as nx
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
two = []
for a, b in itertools.combinations(ico, 2):
    if abs(np.linalg.norm(a - b) - 2) < 1e-9:
        m = (a + b) / 2; m /= np.linalg.norm(m); two.append(m)
assert len(two) == 30
G = nx.Graph()
for i, j in itertools.combinations(range(30), 2):
    if abs(np.degrees(np.arccos(np.clip(two[i] @ two[j], -1, 1))) - 36) < 1e-6: G.add_edge(i, j)
X = ico[0]; nb = [Y for Y in ico if abs(np.linalg.norm(Y - X) - 2) < 1e-9]
Y = nb[0]; Z1, Z2 = [Z for Z in nb if abs(np.linalg.norm(Z - Y) - 2) < 1e-9]
def face(d):
    d = d / np.linalg.norm(d); return [i for i in range(30) if two[i] @ d > 1 - 1e-9][0]
H, P1, P2 = face(Y - X), face(Z1 - Y), face(Z2 - Y)
red = -Y / np.linalg.norm(Y)
ring = [i for i in range(30) if abs(np.degrees(np.arccos(np.clip(two[i] @ red, -1, 1))) - 31.7174744) < 1e-4]
assert len(ring) == 5
terms = set([H, P1, P2] + ring)
from networkx.algorithms.approximation import steiner_tree
best = None
others = [i for i in range(30) if i not in terms]
for k in range(0, 8):
    for extra in itertools.combinations(others, k):
        S = terms | set(extra)
        if nx.is_connected(G.subgraph(S)): best = S; break
    if best: break
print('sockets: blue faces', H, P1, P2, '; red corner ring', ring)
print('smallest connected patch:', len(best), 'caps (', len(best) - len(terms), 'fillers ) + 1 red cap in the hollow =', len(best) + 1, 'caps per rim node')
print('whole sphere: 60 rim nodes x', len(best) + 1, '=', 60 * (len(best) + 1), 'caps, plus 13 dodecahedral nodes')
# mirror symmetry: the plane through red and the blue H direction
n = np.cross(red, two[H]); n /= np.linalg.norm(n)
refl = lambda v: v - 2 * (v @ n) * n
img = {face(refl(two[i])) for i in best}
print('patch is mirror-symmetric (plane through the red and the hexagon blue):', img == best)
fill = sorted(best - terms); print('fillers', fill, 'angles to red', [round(float(np.degrees(np.arccos(two[i] @ red))), 2) for i in fill])
mir = {i: face(refl(two[i])) for i in range(30)}
assert all(mir[i] in terms for i in terms)
pairs = sorted({tuple(sorted((i, mir[i]))) for i in others})
bestS = None
for k in range(0, 6):
    for extra in itertools.combinations(pairs, k):
        S = set(terms) | {x for pr in extra for x in pr}
        if nx.is_connected(G.subgraph(S)) and (bestS is None or len(S) < len(bestS)): bestS = S
    if bestS: break
print('smallest MIRROR-SYMMETRIC patch:', len(bestS), 'caps + 1 red cap =', len(bestS) + 1, 'per rim node; sphere:', 60 * (len(bestS) + 1), 'caps')
print('fillers', sorted(bestS - terms), 'angles to red', [round(float(np.degrees(np.arccos(two[i] @ red))), 2) for i in sorted(bestS - terms)])
