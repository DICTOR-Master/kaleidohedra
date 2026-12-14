"""Shared pyrochlore network (DICTO 14 Dec 2026: "that's what I meant earlier by a possible shared pyrochlore network"): truncated
tetrahedra meeting truncated octahedra corner to corner. (a) Around one TO: the largest sets of corner-only TTs (tt_corners.py) with
no two overlapping. (b) The same inside the TO-pyrochlore network: the TO plus its four hexagon neighbours of the other class; TTs may
not overlap any of the five. Exact (tt_corners.py machinery). With Claude (Anthropic)."""
import itertools, sys
sys.argv = ['x']; exec(open('tt_corners.py').read().split("ok = rank(")[0])
place = {}
for o in (1, -1):
    for c in TOc:
        for p in TTc0: place[(o, tuple(c[i] - o*p[i] for i in range(3)))] = None
cor = [(o, t) for (o, t) in place if rank(inter(TOh + Htt(o, t))) == 0]
assert len(cor) == 48
# TO centres here: hexagon neighbours at (+-4,+-4,+-4)? TO corners perms(0,2,4): hexagon plane n=(1,1,1), d=6 -> neighbour at 2*6/3*(1,1,1)=(4,4,4)
def TOat(c): return [(n, d + sum(n[i]*c[i] for i in range(3))) for n, d in TOh]
NB = [(4, 4, 4), (4, -4, -4), (-4, 4, -4), (-4, -4, 4)]                                   # one alternate set: the network's four links
for c in NB: assert rank(inter(TOh + TOat(c))) == 2
def clash(a, b): return rank(inter(Htt(*a) + Htt(*b))) == 3
print('pair checks...', flush=True); C = {(a, b): clash(cor[a], cor[b]) for a, b in itertools.combinations(range(len(cor)), 2)}
def maxsets(idx):
    """largest sets with no two overlapping = maximum cliques of the compatibility graph (networkx, exact enumeration)."""
    import networkx as nx
    G = nx.Graph(); G.add_nodes_from(idx)
    G.add_edges_from((a, b) for a, b in itertools.combinations(idx, 2) if not C[(min(a, b), max(a, b))])
    cl = list(nx.find_cliques(G)); m = max((len(c) for c in cl), default=0)
    return [m, [sorted(c) for c in cl if len(c) == m]]
A = maxsets(list(range(len(cor))))
print('(a) around one TO: at most', A[0], 'corner-only TTs, no two overlapping;', len(A[1]), 'such sets')
S = A[1][0]; print('    one set: TO corners used', sorted({tuple(int(x) for x in list(inter(TOh + Htt(*cor[i])))[0]) for i in S}))
print('    TT-TT contacts in it:', dict(__import__('collections').Counter({-1: 'none', 0: 'corner', 1: 'edge', 2: 'face'}[rank(inter(Htt(*cor[a]) + Htt(*cor[b])))] for a, b in itertools.combinations(S, 2))))
free = [i for i in range(len(cor)) if all(rank(inter(TOat(c) + Htt(*cor[i]))) < 3 for c in NB)]
print('(b) in the network: corner-only TTs not overlapping the four linked TOs:', len(free), 'of 48')
B = maxsets(free); print('    at most', B[0], 'together;', len(B[1]), 'sets')
if B[1]:
    S = B[1][0]; print('    contacts of one set with the linked TOs:', [[{-1: 'none', 0: 'corner', 1: 'edge', 2: 'face'}[rank(inter(TOat(c) + Htt(*cor[i])))] for c in NB] for i in S])
good = A[0] == 24 and B[0] == 12 and rank(inter(TOh + Htt(1, (0, 0, 0)))) == 3   # control: TT at the TO's centre overlaps
print('FINAL ok' if good else 'FINAL FAIL')
